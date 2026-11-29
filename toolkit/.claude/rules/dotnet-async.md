---
paths:
  - "**/*.cs"
---

# Async checks for C#

Apply these when the change touches async code or I/O. They are review questions, not mechanical rewrites: check that each fits this code and explain any change you propose.

- Are you adding a blocking call on async work (`.Result`, `.Wait()`, `GetAwaiter().GetResult()`, `Thread.Sleep`)? Blocking can deadlock where there is a single-threaded synchronization context (UI, classic ASP.NET).
- Should the caller be able to cancel? Accept a `CancellationToken` where the surrounding code does, and pass it to every downstream call that takes one. Cancellation is cooperative. Adding a parameter to a public method or interface is a breaking change for callers and implementers.
- A token that is accepted but ignored does nothing. Check that each implementation in this repository passes it on or checks it.
- Do exceptions and cancellation reach the caller? Look for unawaited tasks; assigning a task to a variable or `_` can silence a warning without fixing the problem.
- `async void` belongs to event handlers. Check framework-required signatures before changing one.
- Do not wrap I/O-bound async APIs in `Task.Run`. `Task.Run` is for CPU-bound work.
- Sequential or concurrent? Only use `Task.WhenAll` if the operations are independent and the objects involved allow concurrent use (a `DbContext`, for example, does not).
- Do not remove `async`/`await` just to return the task: it changes exception and `using` behaviour.
- `ConfigureAwait(false)`: follow what the project already does. It matters mainly in general-purpose library code.
- `ValueTask`: await it once; do not introduce it without a measured reason.
- `HttpClient`, database connections and contexts: follow the lifetime and reuse pattern the project already uses.
