# dotnet-csharp

A Claude Code plugin with one skill and one read-only review agent for engineering work in C# and .NET repositories. It asks Claude to check the
repository's SDK, target frameworks and commands first, keep changes in scope, verify with the .NET CLI and say what was not run.

**Experimental.** This is not an Anthropic product and has not been reviewed or endorsed by Anthropic.

## What it does and does not do

- Covers understanding code, implementing, debugging, reviewing, building, testing and performance work.
  Extra references load only for performance, model inference and delegation tasks.
- Framework-specific checks cover ASP.NET Core and libraries or multi-targeted projects only.
- It is guidance the model can fail to follow, not enforcement. No measured improvement in results is claimed.

## Requirements

Claude Code with plugin support. The .NET SDK your repository needs, if Claude is to build or test it.

## Contents and permissions

| Component | What it is |
|---|---|
| `skills/engineering/` | The skill and three on-demand references (performance, model inference, delegation) |
| `agents/dotnet-reviewer.md` | Read-only reviewer (`Read`, `Grep`, `Glob`; model `sonnet`), invoked as `dotnet-csharp:dotnet-reviewer` |
| `evals/` | Behavior test cases for maintainers; not loaded in normal use |

No hooks, MCP or LSP servers, `bin/`, dependencies, telemetry, external services or model downloads. The plugin sends
and fetches nothing itself, and Claude Code's normal permission prompts apply. The only scripts are
`evals/*/setup.sh`: they run only when you start `claude plugin eval` with `--scaffold`, and write small sample files
into the eval's temporary directory. Following the skill may lead Claude to propose `dotnet` commands, which execute
code from your repository and its packages.

Inspect a plugin before installing it: every file here is plain text. After installing, `claude plugin details
dotnet-csharp@dotnet-toolkit` lists the components and their estimated context cost.

## Install

You need read access to the repository that hosts the marketplace. The two commands below work once the plugin
files are on that repository's default branch.

```bash
claude plugin marketplace add nkangmin/claude-dotnet-toolkit
```

```bash
claude plugin install dotnet-csharp@dotnet-toolkit
```

To try it from a clone for one session, without installing:

```bash
claude --plugin-dir plugins/dotnet-csharp
```

## Use

Claude can load the skill by itself for .NET tasks. To invoke it directly, in a session:

```text
/dotnet-csharp:engineering
```

## Update

Auto-update is off by default for third-party marketplaces. Update explicitly, then restart Claude Code.

```bash
claude plugin marketplace update dotnet-toolkit
```

```bash
claude plugin update dotnet-csharp@dotnet-toolkit
```

Releases are identified by `version` in `.claude-plugin/plugin.json`; an unchanged version means no update.

## Disable or uninstall

```bash
claude plugin disable dotnet-csharp@dotnet-toolkit
```

```bash
claude plugin uninstall dotnet-csharp@dotnet-toolkit
```

## Compatibility

Validated, installed from a local marketplace path and evaluated with the Claude Code 2.1.332 CLI on macOS. Installing from the GitHub address has not been tested. No minimum version is declared. Other operating systems and
surfaces (desktop app, IDE extensions, web) have not been tested.

## Support

Open an issue at <https://github.com/nkangmin/claude-dotnet-toolkit/issues>.

## License

MIT. See [LICENSE](LICENSE).
