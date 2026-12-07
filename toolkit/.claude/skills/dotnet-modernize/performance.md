# Stage 4: performance

No change without a measurement.

1. Find hot paths from the user, profiling data or an existing benchmark. None known: ask. Do not optimize everything.
2. Measure before: BenchmarkDotNet in a separate project, Release build. Adding the package needs approval.
3. One change at a time. Measure after. Keep it only if the gain is clear beyond the error margin and tests pass; otherwise revert.

Look for, in this order:
- Algorithm and data structure (repeated linear lookup, N+1 queries, loading more than needed)
- Blocking on async, unnecessary sequential I/O
- Repeated allocation in hot loops: string building, closures, LINQ, boxing
- `FrozenDictionary`/`FrozenSet` for read-mostly data, `SearchValues`, source-generated `Regex`, JSON and logging
- Only when measurements justify it: `Span<T>`, `ArrayPool<T>`, `ValueTask`, structs, `unsafe`

Runtime settings (Server GC, Native AOT, trimming, ReadyToRun) change deployment behaviour: ask.

Report before and after numbers, with the benchmark command.
