# Performance work in .NET

## Start from a goal and evidence

1. State the goal: which operation, which metric (throughput, p95/p99 latency, allocation rate, GC pause, working set, CPU time, database round trips, startup time, operating cost), under what load and deployment limits.
2. Locate the bottleneck with what is available: profiles, traces, `dotnet-counters` / `dotnet-trace` if already installed, application metrics, database query plans, or the repository's benchmarks.
3. Without a measurement, call the cause a hypothesis.

## Consider only the costs that apply

Algorithmic complexity; allocations and GC; copying; lock contention; parallelization overhead; memory bandwidth; cache locality; I/O; serialization; database query count and shape; network round trips.

Fix the largest cost first. An algorithm, query, or round-trip fix usually matters more than micro-tuning.

## Stay within real limits

The goal is better useful throughput or latency inside the deployment's CPU and memory limits (including container limits), not maximum CPU use or unlimited memory. Bound caches, pools, buffers, concurrency, queues, and retries, and decide what happens when a bound is reached.

## Low-level techniques

Pooling (including `ArrayPool<T>`), `Span<T>` / `Memory<T>`, `System.IO.Pipelines`, `ValueTask`, caching, SIMD, Native AOT, `unsafe`, native code, and hardware acceleration each need all of:

- evidence that this path matters;
- support on every target framework, OS, and architecture, with a fallback where hardware varies;
- clear ownership (a pooled buffer is returned once and never used afterwards);
- a gain worth the added complexity.

`ValueTask` may be consumed only once. Native AOT and trimming restrict reflection and dynamic code, so check the dependencies first.

## Compare before claiming

- Compare before and after with the same workload, in a Release build, with enough runs to see the noise.
- For microbenchmarks use the repository's benchmark setup (for example BenchmarkDotNet) if it has one; ask before adding one. A microbenchmark does not show end-to-end improvement.
- Check that behavior is unchanged with tests.
- Report the numbers, environment, trade-offs, and what was not measured. Without a meaningful comparison, do not claim a speedup.
