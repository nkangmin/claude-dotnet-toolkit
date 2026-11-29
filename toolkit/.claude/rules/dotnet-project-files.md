---
paths:
  - "**/*.csproj"
  - "**/*.sln"
  - "**/*.slnx"
  - "**/*.props"
  - "**/*.targets"
  - "**/global.json"
  - "**/[Nn]u[Gg]et.[Cc]onfig"
---

# Editing .NET project and build files

- These files affect many projects. Say which projects an edit reaches before making it.
- MSBuild imports only the first `Directory.Build.props` found walking upward unless that file imports the parent. Check which one applies.
- With central package management (`Directory.Packages.props`), versions go in `PackageVersion` there, not on `PackageReference`.
- Non-SDK-style projects (no `Sdk` attribute) list files explicitly and may use `packages.config`. Do not convert them unless asked.
- Never add or change package sources or credentials unless asked.
