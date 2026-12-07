# Compatibility

Checked 2026-11-29.

## Tested
macOS (x86_64), Bash 3.2, PowerShell 7.7.0, .NET SDK 10.0.404, Claude Code 2.1.332.
Installer tests passed for both scripts and across them. `/context` showed the base core rule, the `aspnetcore` profile and both skills.
Path-scoped rules (one run each, `claude -p`, Haiku, session transcript inspected): reading a `.cs` file loaded `dotnet-async.md`,
reading a `.csproj` loaded `dotnet-project-files.md`, and reading `README.md` loaded neither. Writing a new file without reading one was not tested.

## Not tested
Windows, Linux, Windows PowerShell 5.1, other shells and Claude Code versions, the IDE/desktop/web surfaces,
`shellcheck` and PSScriptAnalyzer.
A [CI workflow](../.github/workflows/ci.yml) covers installer tests on Ubuntu and macOS, an installer smoke test on Windows
and `shellcheck`; no results from it are recorded here yet, so those items stay listed as not tested.

## .NET versions
Source: [.NET support policy](https://dotnet.microsoft.com/en-us/platform/support/policy/dotnet-core).

| Version | Microsoft support | Toolkit |
|---|---|---|
| .NET 11 | supported (STS, to 2028-11-14) | guidance applies; **not tested** |
| .NET 10 | supported (LTS, to 2028-11-14) | sample built and tested |
| .NET 9 | **ended** 2026-11-10 | not supported, not tested |
| .NET 8 | **ended** 2026-11-10 | not supported, not tested |
| .NET 7 and earlier, .NET Core | ended | not supported |
| .NET Framework | separate [lifecycle](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-net-framework) | not supported, not tested |

"Not supported" means the project makes no promise. The rules can still be installed; the `legacy` profile only asks Claude
to be careful and report what it could not build. Nothing retargets your projects.

## Verify in your setup
In Claude Code use `/context`, `/status`, `/permissions`; in a terminal, `claude doctor`.
Whether the example `ask` rules catch every way of writing a file (for example shell redirection) is unverified.
