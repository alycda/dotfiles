#!/usr/bin/env bash
# Usage: report-uncached-builds.sh [BASE_REV]
#
# List the derivations each configuration would *compile* on switch, because
# no configured substituter (cache.nixos.org) has a binary for them. With
# BASE_REV, also flag the ones that are new relative to that commit.
#
# eval-configurations.sh proves every config evaluates; it builds nothing, and
# the aarch64-darwin closures cannot be built on a Linux runner anyway. So a
# lockfile bump can pass CI and still fail at `darwin-rebuild switch`: the
# 2026-11 bump moved swift-format to a version Hydra had no binary for, and
# the local build died on macOS 15 (PR #224); teleport on main had the same
# shape. Both showed up in `nix build --dry-run`, which needs no builder for
# the target system: it instantiates the derivations and asks the substituters
# which outputs exist.
#
# This reports; it never fails on what it finds. Being uncached is not being
# broken, and some things are always local (VS Code marketplace extensions,
# our own overrides and source builds). So the full list goes to the job
# summary, and only names that are uncached here but were NOT uncached at
# BASE_REV become warnings. Comparing by name, not drv path, is deliberate:
# a nixpkgs bump changes the drv path of every always-local package, but not
# its name. Comparing by pname (name without version) also absorbs version
# bumps: marketplace VS Code extensions and claude-code are uncached at every
# version, so a bump is not news. What is news is a package that was cached at
# the base and is not now, at the same or a new version: teleport 18.10.0
# (same version, lost its binary) and swift-format 6.4.0 -> 6.4.2 (the new
# version was never cached). Both are absent from the base's uncached list.
#
# "Compile" means: not a fixed-output fetch, and not a trivial builder.
# runCommand, writeText, buildEnv, symlinkJoin and the home-manager/nix-darwin
# glue built on them all pass `buildCommand`; a real mkDerivation build runs
# its phases and has none. preferLocalBuild/allowSubstitutes do not separate
# the two: most glue sets neither.
#
# BASE_REV is read with `git+file:...?rev=`, so the checkout must contain it
# (actions/checkout needs fetch-depth: 0).
#
# SC2016: the backticks in single quotes are literal Markdown code spans.
# shellcheck disable=SC2016
set -euo pipefail
export LC_ALL=C # comm needs both sides sorted in the same collation

base_rev="${1:-}"
summary="${GITHUB_STEP_SUMMARY:-/dev/null}"
workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT

head_ref="."
base_ref=""
if [ -n "$base_rev" ]; then
  base_ref="git+file://${PWD}?rev=$(git rev-parse "${base_rev}^{commit}")"
fi

# uncached FLAKE_REF ATTR_PATH -> sorted unique "pname<TAB>name" lines.
uncached() {
  local ref="$1" attr="$2"
  # The dry-run plan goes to stderr. "will be built:" heads the list
  # ("this derivation" or "these N derivations"); a "will be fetched"
  # header or the end of output closes it.
  if ! nix build --dry-run "${ref}#${attr}" 2>"$workdir/dry.txt"; then
    cat "$workdir/dry.txt" >&2
    return 1
  fi
  awk '/will be built:/ {on=1; next} /will be fetched/ {on=0} on && /^  \/nix\/store\// {print $1}' \
    "$workdir/dry.txt" >"$workdir/drvs.txt"
  [ -s "$workdir/drvs.txt" ] || return 0
  xargs nix derivation show <"$workdir/drvs.txt" | jq -r '
    (.derivations // .) | to_entries[] | .value
    | select(any(.outputs[]; has("hash") or has("method")) | not)
    | select((((.env // {}) + (.structuredAttrs // {})) | has("buildCommand")) | not)
    | (((.env // {}) + (.structuredAttrs // {})).pname // .name) as $p
    | "\($p)\t\(.name)"' | sort -u
}

{
  echo "## Builds with no cached binary"
  echo
  echo "What each configuration would compile locally on switch."
  if [ -n "$base_rev" ]; then
    echo "**New** = not on this list at \`${base_rev}\`; those are also raised as warnings."
  else
    echo "No base revision given, so nothing is marked new."
  fi
  echo
} >>"$summary"

report() {
  local label="$1" attr="$2" head_rows base_rows new_pnames
  echo "→ ${label}"
  head_rows="$(uncached "$head_ref" "$attr")"

  new_pnames=""
  if [ -n "$base_ref" ]; then
    # A config that does not exist at the base yields an empty list, which
    # marks everything in it new. That is the right answer for a new config.
    base_rows="$(uncached "$base_ref" "$attr" 2>/dev/null || true)"
    new_pnames="$(comm -23 <(cut -f1 <<<"$head_rows" | sed '/^$/d' | sort -u) \
                           <(cut -f1 <<<"$base_rows" | sed '/^$/d' | sort -u))"
  fi

  printf '### `%s`\n\n' "$label" >>"$summary"
  if [ -z "$head_rows" ]; then
    echo "  (none)"
    printf 'None.\n\n' >>"$summary"
    return 0
  fi

  local new_names=""
  while IFS=$'\t' read -r p n; do
    if grep -qxF -- "$p" <<<"$new_pnames"; then
      new_names+="$n"$'\n'
      echo "  NEW $n"
      echo "- **new** \`$n\`" >>"$summary"
    else
      echo "      $n"
      echo "- \`$n\`" >>"$summary"
    fi
  done <<<"$head_rows"
  echo >>"$summary"

  if [ -n "$new_names" ]; then
    echo "::warning title=New uncached builds (${label})::$(sed '/^$/d' <<<"$new_names" | paste -sd ' ' -)"
  fi
}

for name in $(nix eval --json .#darwinConfigurations --apply builtins.attrNames | jq -r '.[]'); do
  report "darwinConfigurations.${name}" "darwinConfigurations.\"${name}\".system"
done

for name in $(nix eval --json .#homeConfigurations --apply builtins.attrNames | jq -r '.[]'); do
  report "homeConfigurations.${name}" "homeConfigurations.\"${name}\".activationPackage"
done
