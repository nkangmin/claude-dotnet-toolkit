# Profile: older .NET Core and .NET Framework

- Out-of-support targets stay as they are unless the user asks to migrate. You may mention the support status once.
- Check whether the project is SDK-style. Non-SDK-style and Windows-only projects may need Visual Studio's MSBuild and `nuget restore`; the `dotnet` CLI may not be able to build them. If you cannot build, say the change is unverified.
- Use only language features and APIs available to the project's `LangVersion` and target.
- Add new files to non-SDK-style project files explicitly.
- Do not convert project format, `packages.config`, or configuration files unasked.
