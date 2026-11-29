# Profile: class library / NuGet package

- Treat public and protected members as a contract. Prefer additive changes; call out source, binary and behaviour breaks.
- Adding a parameter (even optional) to a public method is a binary break; consider an overload.
- Check every target framework in `TargetFrameworks`; APIs may not exist on older ones.
- Keep dependencies minimal; each new one is inherited by consumers.
- Follow the project's XML documentation, `ConfigureAwait` and versioning conventions.
- Never change the package version or run `dotnet nuget push` unless asked.
