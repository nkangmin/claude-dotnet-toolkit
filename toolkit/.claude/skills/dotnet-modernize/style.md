# Stage 2: code style and language features

Default language version follows the target framework (net8.0: C# 12, net10.0: C# 14, .NET Framework: C# 7.3). Do not raise `LangVersion`.

1. Add to `.editorconfig` under `[*.cs]` (keep the repository's existing choices):
```ini
csharp_style_namespace_declarations = file_scoped
dotnet_diagnostic.IDE0161.severity = suggestion
dotnet_diagnostic.IDE0290.severity = suggestion
dotnet_diagnostic.IDE0028.severity = suggestion
dotnet_diagnostic.IDE0090.severity = suggestion
dotnet_diagnostic.IDE0305.severity = suggestion
dotnet_diagnostic.IDE0005.severity = suggestion
```
2. Apply one group at a time, then run the gate:
```bash
dotnet format <solution> style --diagnostics IDE0161 --severity info
```
Order: IDE0161, then IDE0005, IDE0090, IDE0028, IDE0290, IDE0305.

## Review the diff for these
- IDE0305 (`.ToList()` to `[.. x]`) can change the runtime type behind an interface.
- IDE0290 (primary constructors): parameters are mutable; keep `readonly` fields, and keep constructors that validate or that DI or serializers depend on.
- Records, `required`, `init`: change equality or construction rules. Public types: ask.

## Naming (IDE1006)
`dotnet format` reports but does not fix it. Add naming rules matching the dominant existing convention, list violations with `--verify-no-changes`, then rename private and local symbols by hand. Public names are API: ask. Check reflection, serialization, configuration binding and string references first.
