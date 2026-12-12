# dotnet-csharp

A Claude Code plugin with one skill and one read-only review agent for engineering work in C# and .NET repositories. It asks Claude to check the repository's SDK, target frameworks and build setup first, keep changes in scope, verify with the project's own tooling and say what was not run.

**Experimental.** This is not an Anthropic product and has not been reviewed or endorsed by Anthropic.

## What it does and does not do

- Covers understanding code, implementing, debugging, reviewing, building, testing and performance work. Extra references load only for performance, model inference and delegation tasks.
- Framework-specific checks cover ASP.NET Core and libraries or multi-targeted projects only.
- It is guidance the model can fail to follow, not enforcement. The eval suite is small (3 runs per case); no general improvement in results is claimed.
- It does not replace your project's documentation, build, tests or review.
- Nothing requires a particular model, Hugging Face account, hosted service, GPU or extra dependency.

## Requirements

Claude Code with plugin support, and the .NET SDK your repository needs if Claude is to build or test it.

## Contents and permissions

| Component | What it is |
|---|---|
| `skills/engineering/` | The skill and three on-demand references (performance, model inference, delegation) |
| `agents/dotnet-reviewer.md` | Read-only reviewer (`Read`, `Grep`, `Glob`; model `sonnet`), invoked as `dotnet-csharp:dotnet-reviewer` |

No hooks, MCP or LSP servers, executables, scripts, dependencies, telemetry, external services or model downloads. The plugin sends and fetches nothing itself, and Claude Code's normal permission prompts apply. Following the skill may lead Claude to propose build or test steps, which execute code from your repository and its packages. The skill and agent are instructions that influence which tools Claude uses and how.

## Use

Claude can load the skill by itself for .NET tasks, or you can invoke it as `/dotnet-csharp:engineering`. Automatic loading is not guaranteed; small tasks can run without the skill.

Installation, update, rollback, disabling and uninstalling are described in the repository's top-level README and release notes.

## Compatibility

Validated, installed from a local marketplace folder and evaluated with the Claude Code 2.1.332 CLI on macOS. Installing from the hosted repository has not been tested.

| | Tested | Not tested |
|---|---|---|
| Claude Code | 2.1.332 CLI | Other versions, desktop app, IDE, web |
| OS | macOS | Linux, Windows |
| .NET | Code from two eval cases built afterwards with SDK 10.0.404 (`netstandard2.0`, `net10.0`) | Other SDKs and target frameworks |
| Model provider | The maintainer's default, `sonnet` | Other providers and models |

No minimum version is declared.

## Support

Use the issue tracker linked from the plugin's support link. Include the Claude Code version, plugin version, model provider if not the default, steps to reproduce, and expected and actual behavior. Remove secrets, private source, personal data and production logs. Issues are public and no private reporting channel is documented, so do not post exploit details of a security problem. No response time is promised.

## License

MIT. See [LICENSE](LICENSE).
