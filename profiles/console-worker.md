# Profile: console and worker services

- Keep the existing hosting model (plain `Main`, top-level statements, generic host).
- Long-running loops should observe the stopping token and shut down cleanly.
- Preserve command-line arguments, exit codes and output formats that scripts may depend on.
- In a `BackgroundService`, resolve scoped services through a created scope.
- Do not run the app if it would send messages, write to shared systems or loop indefinitely; ask first.
