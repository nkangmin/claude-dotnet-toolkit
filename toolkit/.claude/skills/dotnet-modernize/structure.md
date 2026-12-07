# Stage 3: folder layout and namespaces

Microsoft has no mandatory layout. A widespread convention:
```
<Name>.slnx (or .sln)
Directory.Build.props
src/<Project>/
tests/<Project>.Tests/
```
Inside a project, group by what the repository already uses (feature or layer). Do not introduce Clean Architecture, CQRS or new projects unasked.

1. Propose a move table (from, to) and wait for approval. Nothing to gain: skip the stage and say so.
2. Move with `git mv`. Update `ProjectReference`, the solution, CI files, Dockerfiles, scripts and relative paths.
3. Namespaces matching folders (IDE0130): report with
```bash
dotnet format <solution> style --diagnostics IDE0130 --severity info --verify-no-changes
```
Fix by hand: applying this rule with `dotnet format` crashes (SDK 10.0.404).

Namespaces are part of the public API and of reflection, serialized type names and migrations. Library or persisted type names: ask before renaming.
