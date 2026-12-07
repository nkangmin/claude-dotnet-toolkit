# dotnet-csharp

A Claude Code plugin with one skill and one read-only review agent for engineering work in C# and .NET repositories. It asks Claude to check the
repository's SDK, target frameworks and commands first, keep changes in scope, verify with the .NET CLI and say what was not run.

**Experimental.** This is not an Anthropic product and has not been reviewed or endorsed by Anthropic.

## What it does and does not do

- Covers understanding code, implementing, debugging, reviewing, building, testing and performance work.
  Extra references load only for performance, model inference and delegation tasks.
- Framework-specific checks cover ASP.NET Core and libraries or multi-targeted projects only.
- It is guidance the model can fail to follow, not enforcement. The eval suite is small (3 runs per case); no general
  improvement in results is claimed.
- It does not replace your project's documentation, build, tests or review.
- Nothing requires a particular model, Hugging Face account, hosted service, GPU or extra dependency. Performance,
  model and delegation guidance applies only when the task calls for it.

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

The skill and agent are instructions that influence which tools Claude uses and how.

Inspect a plugin before installing it: every file here is plain text, and the repository is the source of truth. After installing, `claude plugin details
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

Automatic loading is not guaranteed; small tasks can run without the skill. To stop Claude from loading it by
itself, either disable the plugin (below) or add a deny rule to your Claude Code settings. The rule also blocks
Claude's own use of the skill in every task:

```json
{ "permissions": { "deny": ["Skill(dotnet-csharp:engineering)"] } }
```

The `skillOverrides` setting does not apply to plugin skills.

## Update

Auto-update is off by default for third-party marketplaces. Update explicitly, then restart Claude Code.

```bash
claude plugin marketplace update dotnet-toolkit
```

```bash
claude plugin update dotnet-csharp@dotnet-toolkit
```

Releases are identified by `version` in `.claude-plugin/plugin.json`; an unchanged version means no update.
Before 1.0, any release may change behavior; changes are listed in [CHANGELOG.md](CHANGELOG.md).

## Roll back

There is no rollback command and no release tag yet. Check out the earlier commit in a separate clone and install
from that folder:

```bash
git clone https://github.com/nkangmin/claude-dotnet-toolkit.git dotnet-toolkit-previous
```

```bash
git -C dotnet-toolkit-previous checkout 96e6a88
```

```bash
claude plugin uninstall dotnet-csharp@dotnet-toolkit
```

```bash
claude plugin marketplace remove dotnet-toolkit
```

```bash
claude plugin marketplace add ./dotnet-toolkit-previous
```

```bash
claude plugin install dotnet-csharp@dotnet-toolkit
```

`96e6a88` is version 0.1.0 and `389e113` is version 0.2.0. A folder marketplace is read in place, so keep the clone.

## Disable or uninstall

```bash
claude plugin disable dotnet-csharp@dotnet-toolkit
```

```bash
claude plugin uninstall dotnet-csharp@dotnet-toolkit
```

## Compatibility

Validated, installed from a local marketplace path and evaluated with the Claude Code 2.1.332 CLI on macOS. Installing from the GitHub address has not been tested.

| | Tested | Not tested |
|---|---|---|
| Claude Code | 2.1.332 CLI | Other versions, desktop app, IDE, web |
| OS | macOS | Linux, Windows |
| .NET | Code from two eval cases built afterwards with SDK 10.0.404 (`netstandard2.0`, `net10.0`) | Other SDKs and target frameworks |
| Model provider | The maintainer's default, `sonnet` | Other providers and models | No minimum version is declared. Other operating systems and
surfaces (desktop app, IDE extensions, web) have not been tested.

## Support

Open an issue at <https://github.com/nkangmin/claude-dotnet-toolkit/issues> with the Claude Code version, plugin
version, model provider if not the default, steps to reproduce, and expected and actual behavior. Remove secrets,
private source, personal data, tokens and production logs. Issues are public and no private reporting channel is
documented, so do not post exploit details of a security problem there. No response time is promised.

## License

MIT. See [LICENSE](LICENSE).
