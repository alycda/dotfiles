# TigerStyle, distilled

> Distilled from TigerBeetle's *TigerStyle*
> (<https://github.com/tigerbeetle/tigerbeetle/blob/main/docs/TIGER_STYLE.md>),
> paraphrased, not quoted. Read the original once; this file is the part a
> reviewer applies.

**What was cut, and why.** TigerStyle's safety section expands NASA's Power
of Ten, which `power-of-ten.md` already carries: simple control flow, no
recursion, bounded loops, no allocation after init, smallest scope, short
functions, assertion density, checked return values, pedantic warnings.
Judge those from that rubric. Cut as Zig-specific or house style: passing
large arguments by pointer, in-place init through out pointers, `zig fmt`,
indent and column limits, naming case, comment and commit style, and the
prose. Cut as lower-value for review, although no other rubric here
carries them: splitting compound conditions and stating invariants
positively, not duplicating or aliasing state (the borrow checker catches
mutable aliasing, not stale copies), an options struct for arguments that
are easy to swap, preferring simpler return types, grouping allocation
with its release, and keeping abstractions few. Read the original for
those. Text after **Rust:** is this repo's mapping, not TigerStyle's.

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
4. **Every dependency is a cost**: supply chain, safety, performance,
   build time, multiplied for anything others build on. TigerBeetle allows
   none; the review question is whether this one pays for itself.

## Performance is decided in design

5. **Sketch before you build.** The large wins exist only in design, before
   anything can be profiled. Estimate bandwidth and latency for each of
   network, disk, memory, and CPU; aim to be roughly right. A design doc
   with no sketch has skipped this step.
6. **Slowest resource first, weighted by frequency.** Network, disk,
   memory, CPU, in that order, except that a cost paid a million times can
   outweigh a slower one paid once.
7. **Separate control plane from data plane, and batch.** Batching
   amortizes per-operation cost on every resource, and leaves the control
   plane room for assertions without slowing the data plane.
8. **Run at your own pace.** Don't do the work directly in response to each
   external event; take it in and process it in batches on your own
   schedule. Control flow stays yours and work per period stays bounded.
   **Rust:** an async handler that does the full work per message.

## Limits and errors

9. **Put a limit on everything**: queues, buffers, retries, connections,
   not only loops. Where something must never terminate (an event loop),
   assert that it doesn't. **Rust:** `mpsc::channel()`,
   `unbounded_channel()`, and a `Vec` that grows with input.
10. **Operating errors are handled; programmer errors crash.** An expected
    failure (I/O, bad input) is handled. A violated invariant is a bug:
    the only correct response is to stop, which turns a silent correctness
    bug into a visible one. **Rust:** `Result` versus `assert!`; never a
    `Result` for "this cannot happen". **Rust, at an `extern "C"`
    boundary:** everything the foreign caller passes is input, so a null
    pointer or bad length is an operating error and returns a status code;
    Power of Ten rule 5 and the power-of-ten skill decide how. A panic that
    reaches the `catch_unwind` guard is a programmer error. Power of Ten
    still decides the mechanism (convert it, never unwind into foreign
    frames); this rule adds that its status code is distinct from every
    operating-error code, and that the handle it came from is not used
    again, because its invariants no longer hold. The power-of-ten skill's
    rule 1 says how (handle poisoning).
11. **Handle every error.** The original cites Yuan et al. (OSDI '14): 92%
    of the catastrophic failures studied came from mishandling a non-fatal
    error the software had explicitly signaled. **Rust:** `let _ =`,
    `.ok()`, and `unwrap_or_default()` on a `Result`.
12. **Pass options explicitly at the call site** rather than relying on a
    library's defaults, which can change under you. Defaults are part of
    the implicit interface (`hyrums-law.md`).

## Assertions: where, not how many

Power of Ten rule 5 sets the density. TigerStyle adds placement:

13. **Pair assertions.** Enforce each property on two different paths, for
    example before writing data and again after reading it back.
14. **Assert the negative space.** Assert what must not hold as well as
    what must. Bugs cluster where data crosses from valid to invalid, so
    tests cover that crossing, not only valid input.
15. **Assert relationships between constants at compile time.** **Rust:**
    `const _: () = assert!(...)`, including `size_of::<T>()` for types that
    cross FFI or reach disk.
16. **One condition per assertion**, and implications as
    `if a { assert!(b) }`. A split assertion says which part failed.
17. **Assertions encode understanding; they don't replace it.** A fuzzer
    shows that bugs exist, never that they don't. Build the model first,
    write it down as assertions, then fuzz.

## State and time

18. **Check where you use.** Compute or validate a value immediately before
    its use, and don't introduce it earlier. The gap between check and use,
    in time or in lines, is where the bug lives; TigerStyle calls it
    POCPOU (place-of-check to place-of-use), a cousin of TOCTOU. **Rust:**
    a length validated at the top of a shim and turned into a slice after
    other calls that could have changed it.
19. **Run to completion.** A precondition asserted at the top of a function
    holds through its body only if nothing else runs in between. **Rust:**
    an assertion before an `.await` says nothing about the state after it;
    recheck, or take what you need before awaiting. A foreign callback
    invoked mid-function can re-enter the shim the same way.
20. **Guard against buffer bleeds.** A buffer only partly filled, or with
    padding left unzeroed, sends stale bytes onward: a leak (Heartbleed)
    and a source of nondeterminism. **Rust:** a `#[repr(C)]` struct copied
    out as raw bytes with its padding, a buffer exposed at its capacity
    instead of its filled length, a reused buffer returned whole instead
    of `&buf[..n]`.

## Shape and naming

21. **Push `if`s up and `for`s down.** One parent function owns branching
    and state; helpers compute what should change and stay pure.
22. **`index`, `count`, and `size` are different quantities.** index + 1 is
    a count; count times unit is a size. Most off-by-one errors mix them
    casually. **Rust:** newtypes where a mix is likely.
23. **Units and qualifiers last**, most significant word first:
    `latency_ms_max`, not `max_latency_ms`, so related names sort together.
24. **Show rounding intent when dividing.** **Rust:** `div_ceil`,
    `div_euclid`, or an assertion that the remainder is zero.
25. **Explicitly sized integers in formats.** **Rust:** fixed widths (`u32`,
    `u64`) for anything persisted or sent over a wire, and for FFI struct
    fields the C side declares fixed-width. In an FFI signature, match the
    C declaration exactly: `size_t` is `usize`, `int` is `c_int`. Turning a
    `size_t` length into `u64` breaks the ABI wherever `size_t` is 32 bits,
    wasm32 included. `usize` is fine for in-memory indexing. (TigerStyle
    avoids `usize` everywhere; this repo doesn't, for those reasons.)
