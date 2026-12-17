# Claude Code Guidelines for This Repository

This document provides guidance for Claude Code when working with this dotfiles repository. It captures conventions, preferences, and the philosophy behind this configuration.

## Repository Philosophy

**This repository documents a learning journey with Nix, not just a final configuration.**

The commit history should tell a story of exploration, problem-solving, and evolution. Favor meaningful, incremental commits over large squashes when they help illustrate the "why" behind decisions.

After a solved, verified problem, offer once to invoke the `ce-compound` skill at the completion checkpoint only when the work produced durable project reasoning that is not readily recoverable from the final code, tests, types, comments, or existing documentation, and losing it would plausibly cause recurrence, material risk, or substantial rediscovery. Apply this counterfactual: if the learning document disappeared, would a future engineer reading the final implementation still be likely to repeat the mistake or redo substantial investigation? If not, do not offer. Completion, effort, and diff size alone are not enough. Offer at the checkpoint so a qualifying learning can ship in the PR that produced it, and only where the repository treats captured learnings as tracked, committed knowledge.

Write every report, summary, or handoff to the user through the `ce-noslop` skill. This applies when you are the top-level agent writing to the user, not when you are a subagent reporting to its caller. Do not apply it to code, config, verbatim quotes, or text the user asked to post as written.

## Version Control: Prefer Jujutsu

**Prefer `jj` (Jujutsu) over `git` — but fall back to `git` when `jj` isn't installed.**

`jj` is the default in this repo: reach for it first. It is *not* universally
available, though — ephemeral sandboxes (Claude Code on the web, CI runners,
fresh containers) frequently ship only `git`. When `jj` is missing, use `git`
directly rather than failing or trying to install it, and say which you used.
This is safe: jj is git-backed, so the working tree is a normal git repository
underneath and git operations never corrupt jj state.

### Critical: Always Check Current State First

**BEFORE making any changes, ALWAYS check state first — `jj status` (or
`git status` when `jj` isn't available) — to see:**
- Which commit you're currently on (the working copy `@`)
- What files have been modified
- The parent commit

The user frequently moves between commits during work sessions. Never assume you're on the commit you expect - always verify with `jj status` first.

### Why Jujutsu?

- Non-linear history management
- Easy to reshape and reorganize commits
- Better for iterative development and learning
- Allows experimentation without fear

### Common Workflows

```bash
# CHECK CURRENT STATE FIRST - DO THIS BEFORE ANY WORK
jj status  # or: jj st

# View history
jj log -r 'all()' --limit 20

# Create a new change
jj new

# Edit a specific commit (user does this often)
jj edit <change-id>

# Describe the current change
jj describe -m "Your commit message"

# View a specific commit with diff
jj log -r <change-id> -p --git

# View descendants of a commit
jj log -r '<change-id>::' --limit 10
```

## Commit Strategy: Incremental and Meaningful

### Principles

1. **Tell a story**: Commits should illustrate the learning process
2. **Keep changes focused**: One logical change per commit
3. **Document the "why"**: Commit messages should explain reasoning, not just what changed
4. **Avoid back-and-forth**: Don't add something in one commit only to move it in the next
   - Example: ❌ Add packages to `ditto.nix` → Move packages to module
   - Example: ✅ Create module and import it where needed

### When to Squash vs. Keep Incremental

**Keep incremental when:**
- Changes demonstrate problem-solving (e.g., "Fix rust-analyzer conflict")
- Evolution shows architectural decisions (e.g., "Refactor: Extract to modules")
- Mistakes and fixes teach something valuable
- The journey matters as much as the destination

**Squash when:**
- Commits are just "oops" fixes with no learning value
- The intermediate states don't add context
- You're consolidating experimental changes into a final solution

### Commit Message Format

```
Short imperative summary (50 chars or less)

Longer explanation of the change and why it was made. Focus on:
- What problem does this solve?
- What alternatives were considered?
- What did you learn?
- What tradeoffs were made?

Specific changes:
- Bullet points for key modifications
- File paths and what changed
- Configuration decisions

[Optional: Link to resources or documentation]
```

## Repository Structure

```
dotfiles/
├── darwin/                 # nix-darwin (macOS system config)
│   ├── configuration.nix   # Shared darwin config
│   ├── modules/
│   │   └── homebrew.nix    # Homebrew taps/casks/brews
│   └── profiles/           # Machine-specific configs
│       └── ditto.nix       # Work machine (the only darwinConfiguration)
├── home-manager/           # User-level configuration
│   ├── modules/
│   │   ├── common.nix      # Shared across all profiles (no GUI)
│   │   ├── git.nix
│   │   ├── dev/            # Language tooling modules
│   │   │   ├── nix-lang.nix
│   │   │   └── rust.nix
│   │   ├── ide/            # IDE configurations
│   │   │   ├── vscode.nix
│   │   │   └── vscode-profiles/  # base, jujutsu, rust
│   │   └── tools/          # cheat, helix, gh-dash, agents,
│   │       │               #   agent-skills, claude-code
│   │       └── ...
│   └── profiles/           # User profiles
│       ├── code.nix        # macOS "code" user
│       ├── dev.nix         # Devcontainer / codespaces profile
│       ├── home.nix        # Personal profile
│       └── work.nix        # Work profile
├── lib/
│   ├── charm-nur.nix       # scoped overlay for charmbracelet/nur (crush)
│   ├── core-packages.nix   # Packages shared by devShells + home-manager
│   ├── ghost.nix           # overlay: Ghost CLI + server from the alycda/ghost fork (flake input)
│   ├── inspect.nix         # Ataraxy inspect: release binary repointed at nix openssl
│   └── skills-sh.nix       # skills.sh agent skills pinned via nix-skills
├── tools/                  # Non-Nix tool content wired in by modules/tools/*
│   ├── agents/             # Agent-instruction overlay (AGENTS.md, #40)
│   ├── cheat/              # Cheatsheets + cheatpath config
│   ├── claude/             # Claude rules
│   ├── hackmd/             # npm pin (package.json + lock) for hackmd-cli
│   ├── helix/              # Helix config
│   ├── mise/               # Global mise config for the no-Nix, non-admin account
│                           #   (bootstrap.sh links it to ~/.config/mise; no module)
│   └── venari/             # the rented box: twins of its /srv compose files (Soft Serve,
│                           #   Ghost, Convex) and /etc drop-ins; nothing deploys them
├── secrets/                # agenix/ragenix age-encrypted secrets
├── docker/                 # container notes (per-arch CLAUDE.md) + entrypoint
├── docs/solutions/         # documented solutions to past problems - bugs, practices,
│                           #   workflow patterns - by category, with YAML frontmatter
│                           #   (module, tags, problem_type). Relevant when implementing
│                           #   or debugging in an area one of them covers.
├── CONCEPTS.md             # shared domain vocabulary (entities, named processes,
│                           #   status concepts) with project-specific meaning
├── Dockerfile              # multi-arch (x86_64 + arm64) dev image
├── justfile                # Task Runner recipes
└── flake.nix               # Flake configuration
```

## Design Patterns

### System vs User Configuration

**Darwin (System-level)** - Use for:
- System services that need root access (like homebrew)
- macOS system defaults (dock, finder, etc.)
- Machine-specific hardware configurations
- Packages that need system-level installation

**Home Manager (User-level)** - Use for:
- User packages and tools
- Dotfiles and configurations
- Development environments
- IDE settings

**Rule of thumb**: If it doesn't need sudo, it probably belongs in home-manager.

**Fonts are system-level.** Install Nerd Fonts via darwin `fonts.packages`, not
per-user home-manager — a font is a shared resource every terminal app (Warp,
etc.) must see. TUIs that render glyph icons (gh-dash) show mojibake if the font
is only in a user profile. (Lesson from PR #20.)

**Dock-pinned apps must be Homebrew casks.** `darwin/modules/homebrew.nix` sets
`onActivation.cleanup = "zap"`, which *removes* anything not in the `casks` list —
so the casks list is the authoritative app inventory. Any app referenced in
`dock.persistent-apps` that isn't a managed cask renders as a "?" icon, because
the dock config is applied before the (missing) app exists. Add the cask when you
pin the app. (Lesson from PR #13.)

**Pinning nix-darwin is not set-and-forget.** A pinned rev's `brew bundle`
invocation can be rejected by a newer Homebrew CLI (e.g. `--zap` now needing
`--force-cleanup`). Because `homebrew.onActivation.autoUpdate = true`, the host
updates brew and then self-breaks on its next rebuild against a stale pin. When
this bites, repin to a rev whose brew call matches current brew — and remember the
fixing rev may run `brew` as the configured user (`sudo --user=`), which requires
that user own the Homebrew prefix. (Lesson from PR #35.)

**A third-party tap runs its Ruby inside your activation.** `brew bundle` loads
every formula in `brews`, so a tap that raises takes the whole
`darwin-rebuild switch` with it — on a machine where no `.nix` file changed,
at a time chosen by `onActivation.autoUpdate`. The `cirruslabs/cli` tart
formula started raising when Homebrew 6.0 *disabled* declaring `depends_on
:macos` twice; `brew update` could not fix it (origin/main had the same file)
and neither could waiting (five upstream PRs, three closed unmerged, and the
formula is GoReleaser-generated `DO NOT EDIT`). Prefer nixpkgs for anything
nixpkgs actually has — a pinned input moves when you run `nix flake update`,
not when a background `brew update` decides. Two traps on the way out: a green
`nix build` of a *prebuilt-binary* derivation verifies a hash, not an ABI (run
`<store-path>/bin/<prog> --version` — nixpkgs' tart built fine and then died in
dyld on macOS 15), and `cleanup = "zap"` cannot remove a formula it cannot
load, so uninstall by hand before the switch. Full write-up:
`docs/solutions/build-errors/third-party-tap-formula-aborts-darwin-rebuild.md`

### Module Organization

**Common modules** (`home-manager/modules/common.nix`):
- Core CLI tools everyone needs (ripgrep, helix, jj, just, gh)
- Universal configurations
- Imported by ALL profiles
- **No GUI apps here.** `common.nix` is inherited by the headless `dev`
  devcontainer too, so a heavy GUI closure (e.g. VS Code) gets built into the
  x86 image for nothing - and on the disk-constrained 2012 MBP that overflows
  Docker's disk mid-build. GUI editors belong in the desktop profiles
  (`home.nix`, `work.nix`), which import `modules/ide/vscode.nix` directly.
  In a container you use VS Code Remote: the GUI runs on the host and connects
  in, so `code` is never needed inside.
- **Also keep path-assuming out-of-store symlink modules out of `common.nix`.**
  The agent-skills module mounts skills via `mkOutOfStoreSymlink` pointing at the
  `~/dotfiles` checkout so edits land without a rebuild — but that path doesn't
  exist in the `dev` devcontainer, so the links would dangle silently. Same
  reason as the GUI rule: `common.nix` is inherited by the headless container.
  Import such modules in desktop profiles only. (PR #46.)

**Specialized modules** (`home-manager/modules/dev/*`):
- Language-specific tooling (rust, nix, etc.)
- Opt-in via profile imports
- Keep focused and composable

**Tool modules** (`home-manager/modules/tools/*`):
- Wire non-Nix tool *content* from the top-level `tools/` directory into the
  home (cheat cheatsheets, helix config, the agent-instruction overlay, etc.)
- Keeps editable plaintext config in `tools/` while the module handles
  installation, symlinks, and activation

**Profile-specific** (`home-manager/profiles/*.nix`):
- Machine or context-specific packages
- Import relevant modules
- Keep minimal - prefer modules
- **But don't over-modularize.** "Prefer modules" is not "build a bespoke
  per-tool module for every addition." A single trivial package belongs in a
  profile's `packages` (or `lib/core-packages.nix` if it's a universal
  lightweight CLI — see below), not a hand-written module justified by a
  speculative "the future swap will be one file." PR #44 built a full
  `modules/tools/taskbook.nix`; it was rightly closed in favor of a plain package
  add. Reach for the simplest placement first; promote to a module only when
  there's real config/composition to own. (Note: taskbook first landed in
  `lib/core-packages.nix`, but that list is inherited by the headless container —
  so it now lives in the desktop profiles instead. Simplest ≠ core-packages when
  the tool carries a heavy runtime closure.)

**devShell ↔ home-manager boundary:** when both a flake devShell and
home-manager can provide the same tool, let the devShell ship only the *minimal*
build it needs (e.g. helix as cheat's `$EDITOR`) and let home-manager own the
*full* config. Don't ship two divergent configs — remove the duplicate from the
default devShell, which already inherits it via `inputsFrom`. (Lesson from PR #7.)

### Shared package lists (`lib/core-packages.nix`)

`lib/core-packages.nix` is a single `pkgs: [ ... ]` list imported by **both**
the flake's devShells and home-manager. This is deliberate: the ephemeral
`nix develop` shell and the persistent home-manager environment install the
same core CLI tools, so `cheat`, `jj`, `just`, `gh`, etc. behave identically
whether you're in a throwaway shell or a switched profile. Add a
universally-needed CLI tool here rather than duplicating it in both places.

**Keep it lean.** Because `common.nix` imports this list into *every* profile —
including the headless `dev`/x86 devcontainer — and the devShells pull it too, a
heavy closure here bloats the disk-constrained 2012 MBP image for no container
benefit (same reasoning as the "no GUI in common.nix" rule). Only universal,
lightweight CLIs belong here; a heavy personal tool goes in the desktop profiles'
`packages` (e.g. `taskbook`, whose Node closure lives in `home.nix`/`work.nix`).

### Packaging an npm CLI that nixpkgs doesn't have

`home-manager/modules/tools/hackmd.nix` is the worked example. When a tool
only exists on npm, package it from a **pin-only** `tools/<tool>/package.json`
whose single dependency is the published package, plus the `package-lock.json`
generated from it — then build with `pkgs.importNpmLock.buildNodeModules` and
wrap `node <entrypoint>` in a `writeShellApplication` (which shellchecks the
wrapper for free, and leaves room for a guard — see the last paragraph here).

Use `importNpmLock`, not `buildNpmPackage`'s default `fetchNpmDeps`. The latter
needs an `npmDepsHash` over the whole dependency FOD, which you can only obtain
by running a build and copying the hash out of the mismatch error — impossible
to produce in an environment without Nix, and a second thing to keep in sync
forever. `importNpmLock` fetches each dependency by the integrity hash already
in the lockfile, so the lockfile *is* the pin.

Two consequences of "the lockfile is the pin" that bit on the first use:

- **Every entry in the lock is fetched, not just the ones for the build
  platform.** A dependency that ships per-platform binaries (typescript 7.x
  ships 20 of them) downloads all of them on every machine to install one.
  Pin such a dependency down to a pure-JS version with an npm `overrides`
  entry.
- **npm-declared runtime dependencies are often nothing of the sort.**
  hackmd-cli declares the `oclif` publisher CLI — yeoman, aws-sdk v2 — as a
  runtime dep while its shipped code only ever requires `@oclif/core`.
  Redirect the edge with an `overrides` alias to a package already in the tree
  rather than deleting it, so a surprise `require` gets a real module. (npm
  does not dedupe an alias against the real package, so the aliased target is
  installed twice — cheap next to what the override saves, but not free.)
  Between the two overrides: 770 packages / 263MB → 161 / 50MB.

Both overrides need a comment saying what they buy, because a later
`rm package-lock.json && npm install --package-lock-only` silently reverts to
the fat tree if someone drops them. Add `**/node_modules` coverage to both
`.gitignore` and `.dockerignore` while you are here: the bump procedure runs
npm inside the repo, and `tools/` is in the Docker build context.

One more thing a CLI needs before it belongs in `common.nix`: **a credential
prompt must not be reachable headlessly.** `common.nix` is inherited by the
devcontainer, so anything installed there gets called by agents on machines
where nobody ever ran `login`. A CLI that prompts for a token and re-asks on an
empty answer does not fail there — it spins until killed. Guard the
non-interactive path in the wrapper (`tools/hackmd/token-guard.sh` is the
worked example: no TTY + no token + a command that needs one = exit 1 with the
env var to set), and leave the TTY path alone.

### External agent skills (`lib/skills-sh.nix`)

Skills from [skills.sh](https://www.skills.sh/) install declaratively through
the `nix-skills` flake input ([sudosubin/agents.nix](https://github.com/sudosubin/agents.nix),
formerly `nix-skills`; an auto-refreshed index that pins rev+hash for every
published skill repo).

`lib/skills-sh.nix` calls upstream's **public** `overlays.default` inside
our own overlay and re-exports only the skills we want as
`pkgs.skills-sh.<name>`, wired in both `flake.nix` (mkHome) and
`darwin/configuration.nix` and consumed by
`home-manager/modules/tools/agent-skills.nix`. Calling the overlay function
rather than adding it to `nixpkgs.overlays` keeps upstream's `agent-skills`
tree and its deprecated, warn-on-force `pkgs.skills` alias out of `pkgs`.

**Don't reach into the index's internals again without re-measuring.** Until
2026-09 this file read nix-skills' per-letter data shards and called
`nix/build-skill` directly, because the overlay then parsed ~48MB of JSON per
evaluation (~65s / 3.6GB on 2026-08-04; 18.8s / 2.2GB on 2026-09-21), and
agent-skills.nix is in common.nix. Upstream then renamed the repo, rewrote
its history, switched to one JSON file per repo and moved the builder — and
the scheduled flake update died on `path '.../nix/build-skill' does not
exist`. The same restructure made the overlay cost ~0.04s over a bare
`pkgs.hello` eval, so the reason for the internals was already gone. The
file's header has the measurement command; the header comment in any file
that depends on internals should say what would make the public route good
enough, so the next breakage is a prompt to check.

- **Add a skill**: an entry in `lib/skills-sh.nix`
  (`github.<owner>.<repo>.<skill>`) + a line in agent-skills.nix'
  `externalSkills`. Check the installed SKILL.md `name` matches the deploy
  directory (Crush skips a mismatch silently); if not, `.override { name =
  "<dir>"; }` makes upstream's builder rewrite it — `asd-ste100-skill` needs
  this, because a root-path (`.`) skill is named after its repo
- **The index can drop a live repo.** `supabase/agent-skills` is listed in
  agents.nix's `sources.json` with no data file, so it is pinned by hand
  (`fetchFromGitHub` + subdirectory) until it comes back — and does not move
  with `nix flake update nix-skills` meanwhile
- **Update pins**: `nix flake update nix-skills` (pins can lag upstream HEAD
  by days-to-weeks — they move when the index re-resolves the repo)
- **Plugins are not skills**: anything shipped as a Claude Code plugin
  (e.g. compound-engineering) belongs in
  `tools/agents/plugins/catalog.json`, not here — a plugin already carries
  its skills, so installing them via nix-skills too would duplicate them
- **Tailor by layering, not by forking.** When an indexed skill has the
  right rule set but generic triggers, pin it here and write a thin repo
  skill that delegates to it and carries only what is specific to this
  workflow: which surfaces get which mode, what the local glossary is,
  which sibling skills hand off to it. `tools/agents/skills/ste100` on top
  of `asd-ste100-skill` is the worked example — no rule text of its own, and it
  reads `CONCEPTS.md` as the project's technical-name dictionary, which is
  how a controlled-language skill gets a word list without redistributing
  ASD's. Re-authoring the rules locally would have meant maintaining a
  3,500-word fork for a 150-line difference.
- **Write the layer against the pinned rev, not upstream HEAD.** The
  `ste100` skill was drafted from `danyuchn/asd-ste100-skill` master, which
  had `scripts/ste-lint.py`; the rev the lock installed (indexed 2026-08-30)
  did not, so the repo's own skill named a file the install lacked. The
  pinned SKILL.md itself was self-consistent — checking it would have found
  nothing. Before committing a layering skill, check every path it names
  against the indexed rev (`data/agent-skills/github.com/<owner>/<repo>.json`
  in the locked input, then the file at that rev) or against
  `~/.agents/skills/<name>/` after a switch, and give the skill a fallback
  for anything that can lag
- **For a library, look inside the package before writing a skill for it.**
  Effect v4 ships `AGENTS.md` and `ai-docs/` in its npm tarball, and the
  Effect team's own `effect-ts` skill is only a pointer to them. A local API
  reference would restate that content, and it would go stale at each
  release. The repo's `effect` skill therefore carries what the package
  cannot: a gate on the *installed* major version (the v3 tarball ships no
  agent docs, and `effect-ts` starts with `pnpm add effect@latest`, which
  since v4 GA on 2026-10-01 is an unrequested major upgrade in a v3 project;
  during the RC the same step said `effect@rc`), plus Alyssa's Rust
  mapping. Get version-specific claims from a typecheck against the real
  package, not from memory: typechecking effect-playground against
  4.0.0-rc.117 found `Schema.Date`, a name that v4 keeps with a different
  meaning, and a v4 name written from memory (`Schema.TaggedErrorClass`)
  that did not exist. A source you trust needs the same check. The
  playground's own comment (a `Data.TaggedError` field cannot be named
  `cause`) went into the skill as a rule, and it was false: the renamed
  field typechecks and passes the lesson's tests. Where the guides ship
  also differs by project. Topcoat embeds its guides in the published crates
  (`~/.cargo/registry/src/*/topcoat-<ver>/docs/`), but its `AGENTS.md`
  index exists only in the repo, and `main` drifts from the release. The
  `topcoat` skill reads the crate at the `Cargo.lock` version and the index
  at the matching tag

### When nixpkgs lags: prefer the vendor's own Nix repo over NUR

nixpkgs is a *downstream* packager. For a fast-moving upstream that ships
more often than a volunteer remembers to bump it, `nix flake update` is not
a fix — it locks a newer nixpkgs that still contains the same old package.
Diagnose it that way before reaching for anything: check the pinned rev's
`pkgs/by-name/<xx>/<pkg>/package.nix`, then check nixpkgs **master**, then
check for an open bump PR. If master is stale too, no lockfile move can help.

That is exactly how `crush` ended up three releases behind (nixpkgs 0.88.1
from 2026-08-07 vs upstream 0.91.2 on 2026-08-26, no open PR). The nixpkgs
bumps land every one to three weeks and crush tags weekly, so the drift is
structural rather than a one-off.

The fix is `charmbracelet/nur` as a **direct flake input** (`lib/charm-nur.nix`
+ the `charm-nur` input in `flake.nix`). Three things to carry forward:

- **Prefer the vendor's repo to `nix-community/NUR` even when NUR is what
  surfaced it.** NUR is a meta-index: it *republishes* per-user repos behind
  its own `repos.json` pins, so consuming crush through it adds a staleness
  layer and a large lazy eval surface for one package, and the thing that
  moves the version is NUR's index refresh rather than your lockfile. Taken
  directly, the same expressions are pinned in `flake.lock` and
  `nix flake update charm-nur` is the operation that bumps them. Use NUR
  itself for *discovery* — `nur.nix-community.org/repos/<user>/` is how you
  learn the vendor repo exists and what version it carries.
- **Scope the overlay; never apply the vendor's `overlays.default`.** Charm's
  is `final: prev: import ./pkgs { pkgs = final; }` — it shadows *every*
  Charm attribute in nixpkgs (glow, vhs, gum, …) at the top level. Ours are
  already current in nixpkgs and built from source there; wanting a fresh
  crush is not a reason to silently swap them for prebuilt binaries. Bind the
  set to one attribute (`pkgs.charm-nur.<name>`) instead, and wire that overlay
  in all three places pkgs gets built: `mkHome`, `darwin/configuration.nix`,
  **and** the flake's devShells (`lib/core-packages.nix` is shared with the
  devShells, so an attribute missing there is an evaluation failure).
- **Take the package, not the vendor's home-manager module.** Charm's
  `programs.crush` writes `xdg.configFile."crush/crush.json"` — the exact
  path `home-manager/modules/tools/crush.nix` already owns. Two modules, one
  path, one activation conflict of the kind already catalogued below.

One eval detail worth remembering: a vendor flake's `packages.<system>`
output imports nixpkgs *itself*, with no `config`, so for an unfree package
(crush is FSL-1.1-MIT) forcing it throws regardless of our `allowUnfree`.
Applying their overlay against our own `final` sidesteps that — the package
set gets built with our config. The upside of the switch is that these are
GoReleaser release binaries rather than source builds, and cache.nixos.org
never had a binary for the unfree nixpkgs build anyway, so every machine had
been compiling crush from scratch.

### Configuration Conflicts to Avoid

1. **Overlays**: Set `nixpkgs.overlays` ONLY at darwin system level, not in home-manager modules
2. **Rust-analyzer**: Don't install standalone - rustup provides it (conflicts otherwise)
3. **Shell paths**: Use system shells (e.g., `terminal.integrated.defaultProfile.osx = "zsh"`) instead of nix-managed paths
4. **Base-image package collisions**: The `nixos/nix` image ships its own populated `nix-env` profile in the container, so anything home-manager installs can collide with a package already there and abort activation. This has bitten three times (`git-minimal` #34, `man-db` #60, `bash` #74). Three remedies, chosen by who needs the program:
   - **Ship none** — `programs.<x>.package = null` when you only wanted the module's *config* (see `home-manager/profiles/dev.nix`)
   - **Remove the base copy** — the `nix-env -e` loop in `docker/entrypoint.sh`, when home-manager's version is genuinely required
   - **`lib.hiPrio`** — only for collisions *within* home-manager's own closure; it cannot reach across nix-env profile elements

   A green `nix build` does not catch these: the profile union is computed at activation time on the target machine. Full write-up: `docs/solutions/build-errors/home-manager-bash-collides-with-base-image-profile.md`

   The `hiPrio` remedy has a live instance now, and it is worth knowing as the
   contrast: `ncurses` and `ghostty.terminfo` both provide
   `share/terminfo/g/ghostty` (#116). Both are things *we* asked for, so the
   comparison happens inside home-manager's own `buildEnv` - which reads
   `meta.priority` - and fails at *build* time with a different message
   (`pkgs.buildEnv error: two given paths contain a conflicting subpath`). The
   base-image collisions above fail one layer up, at activation, when nix-env unions
   `home-manager-path` with the base image's profile, where there is no
   priority to compare. Similar-sounding errors, different layers; work out
   which before picking a remedy.

5. **System-level shell config reaches every account**: anything under
   `programs.zsh.*` in nix-darwin is written to `/etc/zshrc` / `/etc/zshenv`,
   which every user on the machine reads - including a non-admin account with
   no Nix, no home-manager, and no way to opt out. `brew shellenv` there puts
   the admin's `/opt/homebrew` on their `FPATH`, and nix-darwin's global
   `compinit` then prompts them about it on every login. Write system-level
   shell config for the account that owns the least, not for the one running
   `darwin-rebuild`. Full write-up:
   `docs/solutions/runtime-errors/zsh-compinit-prompts-every-non-admin-login.md`
6. **Don't hand-list a package a `programs.*` module already provides.** Enabling
   `programs.direnv` installs direnv; also adding `direnv` to `systemPackages` is a
   duplicate. Let the program module own its package. (PR #11.)
7. **Enable the shell, or its hooks never get injected.** home-manager only wires a
   program's shell integration (direnv's `eval` hook, a tool's `wt`/`fzf` init) into
   shells it *manages*. `programs.direnv.enable = true` does nothing until
   `programs.zsh.enable = true` also puts the hook in `.zshrc`. A silent,
   cross-profile breakage. (PR #24.)
8. **Runtime-mutable config must stay unmanaged.** A tool that writes to its own
   config/state at runtime (taskbook's `~/.taskbook.json`, Claude's `~/.claude`
   credentials) breaks on first write if home-manager points that path at a
   read-only Nix-store symlink. Install the binary only; leave the state files
   unmanaged. (PRs #44, #10, #38.)

### Tools Nix Can't Fully Manage

Some tools resist Nix's immutable model. Recurring patterns learned the hard way:

- **SDK / version managers** (rustup, puro, asdf, nvm, rbenv) fight the store —
  they mutate `~/.rustup`, `~/.puro`, etc. at runtime. Don't wrap them in a
  nix-shell. Install globally or via a darwin `system.activationScripts` entry and
  put their bin dir on PATH. (PRs #3, #6; generalizes the rust-analyzer rule.)
- **Not in nixpkgs yet?** Reach for Homebrew before hand-rolling a
  `buildRustPackage` from source, and **never commit a `lib.fakeHash` placeholder**
  — the derivation can't build. PR #19 tried to package `envelope` from source with
  fakeHash and was abandoned; it now installs via a Homebrew cask.
- **Installer-script tools under home-manager activation** (the lazydiff pattern,
  see `home-manager/profiles/work.nix`). Five things bite, all non-obvious:
  1. Run the installer in `lib.hm.dag.entryAfter [ "writeBoundary" ]`, guarded so it
     only runs when missing, with a TODO to replace with a real derivation.
  2. Activation runs with a **sanitized PATH** (no `/usr/bin`) — installers can't
     find `tar`/`curl`/`gzip`. `export PATH=${lib.makeBinPath [ ... ]}:$PATH` with
     the nixpkgs tools. Note an env prefix does **not** cross a `| /bin/sh` pipe, so
     it must be `export`ed inside the piped command, not inlined before it.
  3. Put the tool's bin dir on PATH with `home.sessionPath`, **not** an rc-file
     export — home-manager regenerates `.zshrc`, so the installer's own PATH append
     is discarded.
  4. Guard on the **binary path** (`[ -x "$HOME/.tool/bin/tool" ]`), not
     `command -v tool` — the sanitized activation PATH can't see the tool, so a
     `command -v` guard always fails and reinstalls on every switch.
  5. **Pin the installer version** (`--version x.y.z`); `releases/latest` hits the
     unauthenticated GitHub API (rate-limited, non-reproducible).
  (PRs #32 → #37. #32 merged green but delivered no working binary — see Testing.)
- **Activation ordering for generated imports:** if an activation entry appends an
  `@import` line pointing at a *linked* file, gate it with
  `entryAfter [ "linkGeneration" ]`, not `writeBoundary` — otherwise CLAUDE.md can
  import a rule file that hasn't been symlinked yet. (PR #38; see
  `modules/tools/claude-code.nix`.)
- **Keep a CLI version-matched to its companion extension by pinning a dedicated
  fast-updating input, not nixpkgs.** `claude-code` is pinned to
  `sadjow/claude-code-nix` (ships Anthropic's prebuilt binary, updates hourly)
  because nixpkgs lagged the VSCode extension by a full minor version. The failure
  mode is nasty: a skewed CLI surfaced only as an opaque **"Interrupted"** with no
  version message. If the extension misbehaves, suspect the pin first. (PR #26.)
- **An account with no Nix gets its tools from mise.** A non-admin macOS account
  can't run `darwin-rebuild` and doesn't use home-manager, so `tools/mise/config.toml`
  lists its handful of tools. `tools/mise/bootstrap.sh` (curl-able, safe to run
  again) clones the repo over https, installs mise and links the *directory*
  to `~/.config/mise`, so `mise use -g` edits the tracked file in place with
  comments kept and a new tool shows up as a diff. Steps that prompt stay in
  mise tasks, not the script: piped from curl, stdin is the script itself. Keep the list short and prefer aqua
  (prebuilt) backends: mise falls back to `cargo:` for some tools (jj), and that
  compiles from source. This does not replace `lib/core-packages.nix`; the
  containers still get their tools from Nix.
- **Share a tool's config with that account as a plain file, not a generator.**
  Keep the file in `tools/<tool>/`, have the Nix module read it the way the tool
  loads config anyway (`fromTOML` for helix, git's `include`), and link or
  include the same file on the mise account. Anything tied to a store path, a
  secret, or an installed package stays in the Nix module. `helix.nix` is the
  worked example: it used to repeat `tools/helix/*.toml` inline, "translated by
  hand", and now reads them.
- **Prebuilt binaries installed into a persisted `$HOME` are image-scoped state.**
  nixpkgs' `rustup` patchelfs every toolchain binary it downloads to the glibc of
  the image that installed it, and `~/.rustup` lives in the container's `devhome`
  volume — which outlives image rebuilds. The toolchain then points its ELF
  interpreter at a store path the new image never had, and every shim dies with
  `error: command failed: 'cargo': No such file or directory (os error 2)` —
  ENOENT for the *loader*, naming the binary that is right there. Two rules fall
  out, and both generalize past rustup: **guard activation on whether the tool
  executes, not whether it exists** (an existence check can only ever fix the
  empty case, so activation can never repair state that went bad in place); and
  repair by removing it — `rustup toolchain uninstall` then install, because
  `install --force` re-downloads nothing when the channel manifest says
  "unchanged". Full write-up:
  `docs/solutions/runtime-errors/stale-rustup-toolchain-after-image-rebuild.md`
  (PR #80.)
- **A vendor CLI outlives its service if the contract is public.** #56 was
  "get the ghost.build CLI on PATH" until ghost.build announced it was winding
  down. The CLI repo was client-only, but it shipped the full `openapi.yaml`
  and read `api_url` from config, so the answer was a server for that
  contract (`alycda/ghost`, branch `ghost-server`, run on venari per
  `tools/venari/README.md`), not a rewrite. Two checks before declaring "no
  client patch needed", both missed on the first pass: grep the client for
  assumptions the hosted service made true (`dbName := "tsdb"`, because every
  database had its own instance; one cluster needed a `dbname` field), and
  check how its config library treats an empty env var (viper drops them
  without `AllowEmptyEnv`, so the docs proxy could not be turned off from a
  wrapper). Client side follows the hackmd pattern: a wrapper that sets
  `GHOST_*` env vars (`modules/tools/ghost.nix`), never a managed copy of the
  config file the CLI itself writes. Packaged from the fork as a flake input
  (`lib/ghost.nix`), because the upstream release binary lacks the field.

6. **Terminal capability in the container**: the `nixos/nix` image populates
   none of the FHS paths ncurses is compiled to search, so the dev profile
   installs `ncurses` (+ `ghostty.terminfo`) and sets `TERMINFO_DIRS` to
   `${config.home.profileDirectory}/share/terminfo`. Point it at the profile,
   never at a `/nix/store/...-ncurses-*` path - the latter works right up until
   the next bump or `nix-collect-garbage`. Note ncurses has no `terminfo`
   output; its database is in `$out/share/terminfo`, so plain `pkgs.ncurses` is
   what you want (`pkgs.ncurses.terminfo` is an eval error, not a fallback).
   Full write-up: `docs/solutions/runtime-errors/container-ships-no-terminfo-term-falls-back-to-xterm.md`

## Migration Workflow

When migrating changes from experimental branches:

1. **Analyze thoroughly**: Understand the full change tree
   ```bash
   jj log -r '<commit>::' --limit 20
   jj log -r '<commit>' -p --git
   ```

2. **Plan the story**: Design commits that avoid wasteful back-and-forth

3. **Create incrementally**:
   ```bash
   # For each logical change:
   jj new
   # Make changes
   jj describe -m "Meaningful commit message"
   ```

4. **Document in CLAUDE.md**: Update this file with new patterns or lessons learned

## Common Tasks

### Adding a New Development Tool

1. Decide: system-level or user-level?
2. Prefer the simplest home that fits: `lib/core-packages.nix` for a universal
   CLI, a profile's `packages` for a one-off, a module only when there's real
   config to own (see Module Organization). Is it in nixpkgs? If not, see "Tools
   Nix Can't Fully Manage".
3. Wire it into the profiles that need it: a module gets imported by them; a
   plain package goes in each profile's `packages`. Either way, check whether
   every consumer of that placement should get it — `common.nix`,
   `lib/core-packages.nix`, and `work.nix` all feed the headless devcontainers,
   so gate a desktop-only tool (`lib.optional
   stdenv.hostPlatform.isDarwin`) rather than shipping it into a container.
4. **Shell integration is a separate step from installing the binary.** If the
   tool needs a shell hook (direnv's eval, a directory-changing command like
   worktrunk's `wt switch`), add it to `interactiveShellInit` / `initExtra` and
   guard it so it only loads when the binary is on PATH. (PRs #23, #24.)
5. Document any conflicts or special considerations
6. Commit with clear reasoning

### Creating a New Machine Profile

1. Add `darwin/profiles/<machine>.nix` for system config
2. Add `home-manager/profiles/<machine>.nix` for user config
3. Update `flake.nix` to include both
4. Document machine-specific decisions
5. Consider what should be extracted to common modules

### Testing Changes

The User will decide if and when to run darwin-rebuild/home-manager switch (and darwin-rebuild requires sudo so you can't execute anyways).

```bash
# See justfile for all available commands
just --list
```

**Passing activation is NOT proof a tool works.** A `switch` that exits 0 only
means the config evaluated and applied — it does not mean an installer ran, a
binary landed, or that it's resolvable in a login shell. PR #32 merged green but
delivered no working `lazydiff`; three stacked bugs only surfaced under a clean
tart-VM `darwin-rebuild switch` followed by `zsh -lc 'command -v lazydiff'`.
Verify the end state (binary present *and* on the interactive PATH), ideally in a
throwaway VM, before calling an install done. (PR #37.)

## CI Checks

CI runs on every push and pull request via `.github/workflows/nix.yml`. Two jobs must pass before merging.

### Lint job: `statix` + `deadnix`

**statix** catches Nix anti-patterns. Rules that have caused failures:

- **`empty_pattern`**: Never write `{ ... }:` when a module takes no named arguments — use `_:` instead.
  ```nix
  # ❌ statix flags this as empty_pattern
  { ... }:
  { programs.foo.enable = true; }

  # ✅ correct
  _:
  { programs.foo.enable = true; }
  ```

- **`with` expressions**: Avoid `with pkgs;` — statix flags it. Use explicit `pkgs.` prefixes.

- **`repeated_keys`**: Fires on the **third** assignment sharing a dotted prefix, not the second. Two `foo.a = …; foo.b = …;` statements sit green indefinitely; whoever appends `foo.c = …` gets the failure. That threshold is the whole trap — the breaking change looks purely additive, and the two lines that made it inevitable were already merged and passing. Nest under one attrset instead.
  ```nix
  # ❌ repeated_keys — legal Nix, but the third `age.secrets.` fails the lint job
  age.secrets.agent-instructions = { ... };
  age.secrets.linear-api-key-work = { ... };
  age.secrets.linear-api-key-personal = { ... };

  # ✅ correct
  age.secrets = {
    agent-instructions = { ... };
    linear-api-key-work = { ... };
    linear-api-key-personal = { ... };
  };
  ```
  Hit in #79 adding a third agenix secret. When a repeated prefix reaches two,
  consider collapsing it then — the next person to add one is otherwise doing
  an unrelated refactor inside their own change.

**deadnix** finds unused bindings. Any argument listed in the function signature but never referenced in the body will fail CI:

```nix
# ❌ deadnix: lib is declared but never used
{ pkgs, lib, ... }:
{ environment.systemPackages = [ pkgs.git ]; }

# ✅ correct — only declare what you use
{ pkgs, ... }:
{ environment.systemPackages = [ pkgs.git ]; }
```

**skill frontmatter** (`.github/scripts/check-skill-frontmatter.sh`, via
`nix shell nixpkgs#yq-go`) checks each `tools/agents/skills/*/SKILL.md` against
the rules Crush's skill loader enforces: the YAML must parse, `name` must match
the directory, and `description` must be at most **1024 bytes**. Crush uses Go's
`len()`, so the limit is bytes, not characters: an em-dash costs 3. Crush skips
a skill that fails with no visible error. cf-now (1043 bytes) and
entity-level-git (1146) were skipped until they were trimmed. The first guess
was that nested colons broke the YAML. They did not: `:` is literal inside a
`>` block scalar.

### Check job: `nix flake check --all-systems` + config evaluation

The flake must evaluate cleanly across all systems. This catches type errors, missing attributes, and evaluation failures.

**`nix flake check` alone does not cover the configs anyone switches to.**
It only evaluates output types it recognizes; `darwinConfigurations` and
`homeConfigurations` are skipped with an "unknown flake output" warning, so
for this flake it exercises just the devShells. The check job therefore also
runs `.github/scripts/eval-configurations.sh`, which forces each
configuration's top-level derivation path (`system.drvPath` /
`activationPackage.drvPath`) — full module evaluation with no builds, which
is what lets the aarch64-darwin configs be checked on a Linux runner.

### Running linters locally before pushing

The justfile mirrors CI — prefer the shortcuts over the raw commands:

```bash
just ci      # lint + check, the full local pre-push gate
just lint    # statix + deadnix only
```

Or the raw equivalents:

```bash
nix profile install nixpkgs#statix && statix check .
nix profile install nixpkgs#deadnix && deadnix --fail .
nix flake check --all-systems
./.github/scripts/eval-configurations.sh
```

**Keep `just lint` at parity with CI.** deadnix only exits non-zero with `--fail`,
so both the justfile (`lint-deadnix`) and CI must pass it — otherwise a green
`just ci` silently diverges from CI on dead code. (This drifted for a while:
the justfile ran report-only `deadnix -- .` while CI ran `--fail .`; realigned
so `just ci` is a trustworthy pre-push gate.)

Note the CI workflow pins its GitHub Actions to `@main` and historically leaned
on the now-sunset `magic-nix-cache-action`; treat floating action refs and that
cache step as maintenance landmines. (PR #1.)

### Flake input updates: `update-flake-lock.yml`

`.github/workflows/update-flake-lock.yml` runs `nix flake update` — weekly
on a `schedule:` cron, or on demand via `workflow_dispatch`, where a text
field can scope the update to specific inputs — validates the result, and
opens a PR on the `automation/flake-update` branch. The manual trigger
exists so lockfile updates can be kicked off and validated from anywhere
(including the GitHub mobile app) without needing a checkout on whichever
machine happens to be current; the weekly cron exists so they happen even
when nobody thinks to ask.

**It updates `main`, never the branch you dispatch it from.** The PR it
opens changes only `flake.lock` and targets `main`, so the `flake.nix` the
lock is resolved from, the sources it is validated against, and the tree it
merges into must all be `main`. The checkout is pinned to `main`, and a
dispatch from any other branch now fails in its first step. Before that
guard existed, dispatching it to "validate" the nix-skills fix branch
quietly re-tested `main` and failed with the very error the branch fixed.
To validate a branch, look at `nix.yml` on its PR.

The schedule is only safe because the validation below already gates PR
creation: an unattended run cannot produce a PR for a lockfile that doesn't
evaluate. Two `schedule:` mechanics worth remembering — it fires only for
the copy of the workflow on the **default branch** (editing the cron on a
feature branch changes nothing until it merges), and GitHub **disables
scheduled workflows after 60 days of repo inactivity**, emailing the owner
to re-enable them from the Actions tab.

The wrinkle it works around: **PRs created with the default `GITHUB_TOKEN`
never trigger `pull_request` workflows** (GitHub's anti-recursion rule), so
nix.yml would sit idle on the bot PR. Two compensations:

1. The workflow runs the full check-job validation *before* creating the
   PR, so a PR only ever appears for a lockfile that already evaluates.
2. `workflow_dispatch` is exempt from the anti-recursion rule, so after
   opening the PR it runs `gh workflow run nix.yml --ref
   automation/flake-update`, giving the PR real lint/check runs — the "two
   jobs must pass" rule above holds for bot PRs too.

nix.yml also triggers on pushes to `automation/flake-update`, so a manual
fixup commit on a bot PR is re-validated (bot pushes are exempt from that
trigger; human pushes fire it). Operational notes: the repo setting "Allow
GitHub Actions to create and approve pull requests" (Settings → Actions →
General → Workflow permissions) must stay enabled or PR creation fails; and
a later run force-pushes the branch, superseding any still-open update PR.
That superseding is what keeps the weekly cron from piling up review debt —
an unmerged update PR is rolled forward onto the newest lockfile instead of
a second one opening beside it — but it also means a *narrow* manual
dispatch (`nixpkgs` alone, say) must be merged before the next Monday, since
the scheduled run updates everything and will replace it.

That setting is the one thing the workflow cannot establish for itself, and
it is what the first dispatch died on: `permissions: pull-requests: write`
in a workflow only *narrows* what `GITHUB_TOKEN` may do, so a repo (or
account) setting that withholds PR creation overrides it, and `gh pr
create` is refused identically. PR creation is therefore non-fatal — the
validated lockfile is already pushed by then, so the run dispatches nix.yml
on the branch anyway and writes a compare link into the job summary before
failing. Full write-up:
`docs/solutions/ci-errors/github-actions-not-permitted-to-create-pull-requests.md`

### Uncached builds (informational, non-blocking)

**A green check job does not mean the switch will build.** Evaluation proves
the configs are well-formed. It cannot prove that every package in them has a
binary, and a package with none compiles on the machine at switch time,
where it can fail for reasons no Linux runner sees. #221 moved teleport to a
nixpkgs rev where Hydra had no binary, and ditto's local build died on Go's
cgo LTO check. #224 bumped swift-format to 6.4.2, also unbuilt by Hydra, and
shesfast's local build died in `checkPhase`. Its tests load swift-testing's
macro plugin, which is built for macOS 26 and fails to load on macOS 15. Both
PRs were green.

`.github/scripts/report-uncached-builds.sh` closes the cheap half of that gap.
`nix build --dry-run` needs no builder for the target system, so a Linux
runner can ask the cache which aarch64-darwin outputs exist. The step lists,
per config, the derivations that would compile locally, leaving out
fixed-output fetches and trivial `buildCommand` builders. It raises a warning
only for packages (by `pname`) that the base commit did not already have to
compile. Comparing by pname matters: VS Code marketplace extensions and
claude-code are uncached at every version, so a name-level diff flagged a
dozen of them on every bump. Replayed against history, the step flags exactly
teleport on #221 and exactly swift-format on #224.

It reports and never fails. On a flake-update PR, a warning means "this
bump will compile X on your laptop". That is no proof of a failure, but it is
the thing to check before merging. The expensive half, actually building on
a `macos-15` runner, is not done: it costs macOS minutes for every uncached
build, and it only covers the one OS version the runner has.

### Entity diff (informational, non-blocking)

`.github/workflows/entity-diff.yml` runs [Sem](https://github.com/Ataraxy-Labs/sem)'s
GitHub Action on every PR. It posts a sticky PR comment listing which
functions, classes, and methods changed (entity-level diff via tree-sitter,
not line-by-line) — useful for scanning what actually changed in a module
without reading the full diff. It's display-only: no config, no API keys,
and it never fails the build, so it doesn't gate merging alongside the
lint/check jobs above.

Sem is also installed locally, alongside its siblings weave (entity-level
merge driver) and inspect (review triage) from the same Ataraxy Labs stack.
The three arrive by three routes, each the least-bad available: weave from
nixpkgs (desktop profiles), sem from homebrew-core as `sem-cli` (nixpkgs'
`sem` attribute is an unrelated Semaphore CI tool — same name, wrong
program), and inspect from `lib/inspect.nix`, which fetches upstream's
release binary and repoints it at nixpkgs' openssl. inspect is pointedly
*not* from the `ataraxy-labs/tap` brew tap: that formula's checksum went
stale when upstream moved the release tag, so it cannot install — a live
instance of "A third-party tap runs its Ruby inside your activation" above.
Usage guidance lives in the
`entity-level-git` skill (`tools/agents/skills/entity-level-git/`), not
here — tool-specific depth belongs in on-demand skills, with only a
compact pointer in the always-loaded `tools/agents/preferred-tooling.md`.
Since CI already posts the sem entity diff on every PR, don't post
duplicate entity-diff comments.

## Learning Resources

When adding new Nix patterns or configurations, include links to:
- [Zero to Nix](https://zero-to-nix.com/)
- [Nix Pills](https://nixos.org/guides/nix-pills/)
- [nix-darwin options](https://daiderd.com/nix-darwin/manual/index.html)
- [Home Manager options](https://nix-community.github.io/home-manager/options.xhtml)

## Meta: Updating This Document

This document should evolve as patterns emerge. When you:
- Discover a new pattern or convention
- Solve a tricky problem
- Learn something worth documenting
- See repeated mistakes

**Add it here** and commit with a message explaining what prompted the addition.

---
*Last updated: 2026-09-29 - The scheduled flake update broke on `nix/build-skill` not existing: nix-skills was renamed to agents.nix, history rewritten and restructured. `lib/skills-sh.nix` now goes through upstream's public overlay, which the restructure made cheap (measured), instead of the internals it used to avoid a then-18s eval; supabase-postgres-best-practices is pinned by hand because the index dropped its repo*
*Last updated: 2026-09-22 - Added the `topcoat` skill (tokio-rs/topcoat, with the Effect <-> Topcoat pairing), pinned Rhys Sullivan's `effect-client-wrapper`, and reviewed create-epoch-app; corrected a `cause`-field rule the `effect` skill had copied unverified from effect-playground*
*Last updated: 2026-09-22 - Added the `effect` skill as a layer over the Effect team's pinned `effect-ts` / `effect-v3-to-v4` skills, and recorded the lesson: check whether a library ships its own agent docs in the package (Effect v4 does, v3 does not), gate on the installed version, and verify v3/v4 claims by typechecking against the real package*
*Last updated: 2026-09-21 - Ghost (#56): ghost.build is shutting down, so venari now runs a server for its OpenAPI contract from the alycda/ghost fork, with the CLI packaged from that fork and driven by an env-setting wrapper; recorded the two client-side assumptions (`tsdb` dbname, viper's empty-env handling) that the "no CLI patch needed" plan missed*
*Last updated: 2026-09-21 - Added "prebuilt binaries in a persisted `$HOME` are image-scoped state" to Tools Nix Can't Fully Manage, after a rustup toolchain in the devhome volume survived an image rebuild and left `cargo` erroring ENOENT for a loader that no longer existed — with the corollary that an activation step guarded on "is it installed" can never repair state that went bad in place (#80)*
*Last updated: 2026-09-16 - Verified inspect against a real binary and found its declared install route could never have worked: the ataraxy-labs/tap formula pins a checksum upstream invalidated by moving the v0.1.1 tag, so the brew fails and would abort activation. Replaced it with `lib/inspect.nix` (release binary, tart-style). Two lessons, both already in the tap write-up and both nearly repeated: a tap's risk is its maintenance, so check the formula's age and hash before declaring it, not after; and a prebuilt binary that runs on *this* machine proves little — this one linked Homebrew's openssl by absolute path, so `otool -L` is part of verifying any fetched macOS binary*

*2026-09-16 - Corrected the entity-level-git work after merging main: "none of sem/weave/inspect are in nixpkgs" had been written into the skill and preferred-tooling from a sandbox with no `nix` to check it, and was wrong — nixpkgs carries weave, and its `sem` is a different program entirely. Moved weave to nixpkgs per the third-party-tap lesson, re-verified every sem and weave command against real binaries (two weave commands were wrong), and narrowed the skill's `allowed-tools` from wildcards to read-only subcommands, since a wildcard pre-approves the very `setup`/`login` commands the skill says never to run unprompted. Rule worth keeping: an availability claim about a package set is a checkable fact — check it, or mark it unverified*

*2026-09-16 - Added tools/mise/bootstrap.sh, keeping prompts out of it because a curl-piped script owns stdin*

*2026-09-16 - Made helix.nix read tools/helix/*.toml directly so the mise account can link the same files, and recorded that as the pattern for sharing config with it*

*2026-09-16 - Added `tools/mise/` for the account with no Nix and no admin rights, which can't run a switch, and recorded linking the whole directory so `mise use -g` edits the tracked file in place*

*2026-09-14 - Recorded the layer-not-fork pattern for tailoring an indexed skill (`ste100` over the pinned `asd-ste100-skill`, with `CONCEPTS.md` as its dictionary) and the rule to write the layer against the rev the lock installs, not upstream HEAD, after the ste100 skill named a linter the first pin did not carry (lesson corrected 2026-09-22: the pinned SKILL.md never referenced the linter; the repo's own skill did)*

*2026-09-06 - Recorded that a third-party Homebrew tap executes its
formula Ruby inside activation and can abort a whole `darwin-rebuild switch`
with no local change, after the cirruslabs/cli tart formula started raising
under Homebrew 6.0; includes the two traps found routing around it (a green
`nix build` of a prebuilt binary proves nothing about whether it runs, and
`cleanup = "zap"` cannot uninstall a formula it cannot load)*

*2026-08-29 - Put the flake-update workflow on a weekly cron now that its manual dispatches have proven out, and recorded the two `schedule:` mechanics that make a cron behave unlike a dispatch (default-branch-only, auto-disabled after 60 days idle) plus why branch superseding is what keeps recurring updates from piling up review debt*

*2026-08-28 - Documented preferring a vendor's own Nix repo over nix-community/NUR when nixpkgs lags upstream (crush was three releases behind with nixpkgs master equally stale, so `nix flake update` could not fix it), including why the vendor overlay must be scoped rather than applied at top level and why their home-manager module collides with ours*

*2026-08-28 - Documented the `importNpmLock` pattern for packaging an npm-only CLI (hackmd-cli), including why the lockfile-as-pin approach makes over-declared npm dependencies and per-platform binary packages a build-size problem worth overriding away, and added the rule that a CLI reaching `common.nix` must not be able to hit an interactive credential prompt headlessly*

*2026-08-23 - Recorded the container terminfo fix (#116): why terminal capability is a profile-level concern rather than a devShell one, that `pkgs.ncurses` has no `terminfo` output, and the `ncurses`/`ghostty.terminfo` overlap as the first in-closure collision `lib.hiPrio` actually resolves*

*2026-08-23 - Added "system-level shell config reaches every account" as a fifth configuration conflict after nix-darwin's global `compinit` prompted a non-admin user on every login for directories owned by the admin account*

*2026-08-17 - Recorded why the flake-update workflow's first dispatch could not open its PR ("Allow GitHub Actions to create and approve pull requests" was off; a workflow's `permissions:` block cannot re-grant it) and made PR creation non-fatal so a validated lockfile is never discarded*

*2026-08-17 - Documented the flake-update workflow (`update-flake-lock.yml`), the `GITHUB_TOKEN` anti-recursion rule and its `workflow_dispatch` exemption, and the check job's config-evaluation step (`nix flake check` skips `darwinConfigurations`/`homeConfigurations` as unknown outputs — CI previously only exercised the devShells)*

*2026-08-05 - Added the Ataraxy Labs entity-level git stack (sem/weave/inspect). Decision: full usage went into the on-demand `entity-level-git` skill rather than always-loaded instructions — the agents README's "don't over-centralize tool-specific behavior" non-goal — with only a compact table in `preferred-tooling.md` and a CI cross-reference here*

*2026-08-05 - Documented statix's `repeated_keys` threshold: it fires on the third assignment sharing a dotted prefix, so a green two-key pattern makes the next additive change fail CI (#79)*

*2026-08-04 - Documented the `lib/skills-sh.nix` pattern for declarative skills.sh installs via nix-skills (and why its full overlay is avoided); surfaced the knowledge store (`docs/solutions/`) and `CONCEPTS.md` in Repository Structure; added base-image package collisions as a fourth configuration conflict after it bit a third time (#74)*

*2026-07-28 - Synced Repository Structure with reality (lib/, tools/, secrets/, docker/, modules/tools/); documented the shared `lib/core-packages.nix` pattern; compounded durable lessons mined from closed PRs (#1, #3, #6, #7, #11, #13, #14, #19, #20, #23, #24, #26, #32, #35, #37, #38, #44, #46) into Config Conflicts, a new "Tools Nix Can't Fully Manage" section, System-vs-User, Module Organization, Testing, and CI Checks*
