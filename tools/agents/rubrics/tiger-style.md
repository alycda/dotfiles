# TigerStyle, distilled

> Distilled from TigerBeetle's *TigerStyle*
> (<https://github.com/tigerbeetle/tigerbeetle/blob/main/docs/TIGER_STYLE.md>),
> paraphrased, not quoted. Read the original once; this file is the part a
> reviewer applies.

**What was cut, and why.** TigerStyle's safety section expands NASA's Power
of Ten, which `power-of-ten.md` already carries: simple control flow, no
recursion, bounded loops, no allocation after init, smallest scope, short
functions, assertion density, checked return values, pedantic warnings.
Judge those from that rubric. Also cut: Zig mechanics, house formatting
(indent, column limit, casing), comment and commit style, and the prose.
What remains is what TigerStyle adds that no other rubric here covers.
Text after **Rust:** is this repo's mapping, not TigerStyle's.

## Design goals

1. **Safety, then performance, then developer experience.** All three
   matter; when they conflict, the earlier one wins. Judge a design by
   which of the three it moves, and which way.
2. **Simplicity is the hardest revision, not the first draft.** The simple
   design is the one that meets all three goals at once, and it usually
   takes several sketches to find. A first attempt that drops a goal is not
   simple, only unfinished.
3. **Zero technical debt.** A showstopper found in design is fixed in
   design. No known exponential algorithm, unbounded latency spike, or
   unhandled failure ships with a plan to fix it later. A missing feature
   is acceptable; shipped work that misses the goals is not.

## Performance is decided in design

4. **Sketch before you build.** The large wins exist only in design, before
   anything can be profiled. Estimate bandwidth and latency for each of
   network, disk, memory, and CPU; aim to be roughly right. A design doc
   with no sketch has skipped this step.
5. **Slowest resource first, weighted by frequency.** Network, disk,
   memory, CPU, in that order, except that a cost paid a million times can
   outweigh a slower one paid once.
6. **Separate control plane from data plane, and batch.** Batching
   amortizes per-operation cost on every resource, and leaves the control
   plane room for assertions without slowing the data plane.
7. **Run at your own pace.** Don't do the work directly in response to each
   external event; take it in and process it in batches on your own
   schedule. Control flow stays yours and work per period stays bounded.
   **Rust:** an async handler that does the full work per message.

## Limits and errors

8. **Put a limit on everything**: queues, buffers, retries, connections,
   not only loops. Where something must never terminate (an event loop),
   assert that it doesn't. **Rust:** `mpsc::channel()`,
   `unbounded_channel()`, and a `Vec` that grows with input.
9. **Operating errors are handled; programmer errors crash.** An expected
   failure (I/O, bad input) is handled. A violated invariant is a bug:
   assert and stop, which turns a silent correctness bug into a visible
   one. **Rust:** `Result` versus `assert!`; never a `Result` for "this
   cannot happen".
10. **Handle every error.** The original cites Yuan et al. (OSDI '14): 92%
    of the catastrophic failures studied came from mishandling a non-fatal
    error the software had explicitly signaled. **Rust:** `let _ =`,
    `.ok()`, and `unwrap_or_default()` on a `Result`.
11. **Pass options explicitly at the call site** rather than relying on a
    library's defaults, which can change under you. Defaults are part of
    the implicit interface (`hyrums-law.md`).

## Assertions: where, not how many

Power of Ten rule 5 sets the density. TigerStyle adds placement:

12. **Pair assertions.** Enforce each property on two different paths, for
    example before writing data and again after reading it back.
13. **Assert the negative space.** Assert what must not hold as well as
    what must. Bugs cluster where data crosses from valid to invalid, so
    tests cover that crossing, not only valid input.
14. **Assert relationships between constants at compile time.** **Rust:**
    `const _: () = assert!(...)`, including `size_of::<T>()` for types that
    cross FFI or reach disk.
15. **One condition per assertion**, and implications as
    `if a { assert!(b) }`. A split assertion says which part failed.
16. **Assertions encode understanding; they don't replace it.** A fuzzer
    shows that bugs exist, never that they don't. Build the model first,
    write it down as assertions, then fuzz.

## Shape and naming

17. **Push `if`s up and `for`s down.** One parent function owns branching
    and state; helpers compute what should change and stay pure.
18. **`index`, `count`, and `size` are different quantities.** index + 1 is
    a count; count times unit is a size. Most off-by-one errors mix them
    casually. **Rust:** newtypes where a mix is likely.
19. **Units and qualifiers last**, most significant word first:
    `latency_ms_max`, not `max_latency_ms`, so related names sort together.
20. **Show rounding intent when dividing.** **Rust:** `div_ceil`,
    `div_euclid`, or an assertion that the remainder is zero.
21. **Explicitly sized integers.** **Rust:** required for anything
    persisted, sent over a wire, or passed across FFI; `usize` is fine for
    in-memory indexing, and is never a format. (TigerStyle avoids `usize`
    everywhere.)
22. **Every dependency is a cost**: supply chain, safety, performance,
    build time, multiplied for anything others build on. TigerBeetle allows
    none; the review question is whether this one pays for itself.
