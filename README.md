# Claude Dotnet Toolkit (working name)

Free, open-source rules and skills that help [Claude Code](https://code.claude.com/docs/en/) work in C#/.NET repositories:
look at the repository first, keep changes small, verify with the .NET CLI, and say what was not run.

**Status: 0.1.0, experimental.** A small first comparison found **no improvement in task results, and higher time and token use**
([results](evaluation/results-2026-11-30.md)). Read "Should you use this?" before installing.
The files are guidance that the model can fail to follow; they are not enforcement.

## Should you use this?
On a small, clean repository, probably not for better code: in 12 runs, Claude Code without the toolkit passed 6/6 and with it 5/6,
while the toolkit runs took about 42% longer and cost about 33% more.

What did differ: toolkit runs said more consistently whether formatting was checked, and sometimes ran `dotnet format`.
If you want that, a few lines in your own `CLAUDE.md` may be enough.

The cases the toolkit is written for (large, legacy or multi-target repositories, untrusted code, weaker defaults than your own)
have **not been measured**. Try it on a branch and compare for yourself.

## What gets installed
| File (under `.claude/`) | Loaded |
|---|---|
| `rules/dotnet-core.md` | every session |
| `rules/dotnet-async.md` | when working with `*.cs` |
| `rules/dotnet-project-files.md` | when working with solution, project and build config files |
| `skills/dotnet-survey` | on demand: read-only repository inspection |
| `skills/dotnet-verify` | on demand: build, test, format, report |
| `skills/dotnet-modernize` | only when you type `/dotnet-modernize`: staged modernization (build settings, style, layout, performance) |
| `rules/dotnet-profile-NAME.md` | every session, only for profiles you choose |

No hooks, subagents, MCP servers, API keys or paid services. Your `CLAUDE.md`, `AGENTS.md` and `settings.json` are never created or edited.

Profiles: `aspnetcore`, `library`, `console-worker`, `tests`, `legacy`, `multitarget`.

## Requirements
- Claude Code (tested with 2.1.332).
- To build and test: the .NET SDK your repository requires. If you have none, install one from <https://dotnet.microsoft.com/download>
  and check with `dotnet --list-sdks`. The installer itself does not need .NET.
- Scripts: Bash with `shasum` or `sha256sum`, or PowerShell. Git repository.

Support ranges: [docs/compatibility.md](docs/compatibility.md).

## Get it
Download or clone this repository to a folder **outside** your project. Read the files before running them.
Below, `TOOLKIT` is that folder.

## Install with a script
Run from the root of your repository (the folder containing `.git`).

Bash (preview first, then install):

```bash
bash TOOLKIT/scripts/install.sh install --dry-run --profile aspnetcore
```

```bash
bash TOOLKIT/scripts/install.sh install --profile aspnetcore
```

PowerShell:

```powershell
TOOLKIT/scripts/install.ps1 -DryRun -Profiles aspnetcore
```

```powershell
TOOLKIT/scripts/install.ps1 -Profiles aspnetcore
```

If PowerShell blocks the script, check your execution policy; do not lower it machine-wide just for this.

Behaviour:
- Writes only under `.claude/`; records what it installed in `.claude/dotnet-toolkit.manifest`.
- A file of yours with the same name is **skipped**. `--force` / `-Force` replaces it after saving a backup in `.claude/dotnet-toolkit-backup/`.
- Running it again is safe. After downloading a newer toolkit, run it again: unedited files are updated (with backup), edited ones are skipped.
- No network, no admin rights, no build or restore.

Add `.claude/dotnet-toolkit-backup/` to your `.gitignore`.

## Install by hand
Bash, from your repository root. `-n` keeps existing files (on macOS the command then exits with status 1):

```bash
mkdir -p .claude && cp -Rn TOOLKIT/toolkit/.claude/. .claude/
```

Without Bash: copy the contents of `TOOLKIT/toolkit/.claude/` into your `.claude/` folder and choose **skip** for any existing file.
For a profile, copy `TOOLKIT/profiles/NAME.md` to `.claude/rules/dotnet-profile-NAME.md`.

## CLAUDE.md (optional)
The toolkit works without one. If you want project facts there:
- **You have a CLAUDE.md:** append the useful lines of [extras/CLAUDE.md.template](extras/CLAUDE.md.template) to it. Do not replace it.
- **You have only AGENTS.md:** adding a CLAUDE.md can stop AGENTS.md from loading; put `@AGENTS.md` in the new CLAUDE.md.
- **Neither:** copy the template and fill it in.

## Permission prompts (optional)
[extras/settings.ask.example.json](extras/settings.ask.example.json) makes Claude Code ask before editing project files, changing packages,
publishing or pushing. Merge its `permissions.ask` entries into `.claude/settings.json` yourself. These patterns are not a security boundary.

## Check the installation
```bash
bash TOOLKIT/scripts/install.sh verify
```

PowerShell: `TOOLKIT/scripts/install.ps1 -Action verify`. This checks installed files and lists SDKs; it does **not** build or test.
Manual installs have no manifest, so it reports "not installed by script".
Inside Claude Code, `/context` shows loaded rules and skills.

## Use
Ask as usual. To call a skill directly: `/dotnet-survey` or `/dotnet-verify`.

`/dotnet-modernize` works on a new branch and checks build and tests after each stage. It needs the .NET SDK and a clean git tree.
It changes many files; review the branch before merging. Its effect has not been measured.

## Plugin (separate from the installer)
The `dotnet-csharp` plugin ships one engineering skill and one read-only review agent, and is independent of the files above:
[plugins/dotnet-csharp](plugins/dotnet-csharp/README.md). Release notes: [docs/plugin-release.md](docs/plugin-release.md).

Install from this repository's marketplace:
```bash
claude plugin marketplace add nkangmin/claude-dotnet-toolkit
claude plugin install dotnet-csharp@dotnet-toolkit
```
Update, disable or remove it:
```bash
claude plugin marketplace update dotnet-toolkit
claude plugin update dotnet-csharp@dotnet-toolkit
claude plugin disable dotnet-csharp@dotnet-toolkit
claude plugin uninstall dotnet-csharp@dotnet-toolkit
```
To stop Claude from loading the skill by itself, add `Skill(dotnet-csharp:engineering)` to the deny list in your Claude Code permissions settings.

## Uninstall
```bash
bash TOOLKIT/scripts/install.sh uninstall --dry-run
```

```bash
bash TOOLKIT/scripts/install.sh uninstall
```

PowerShell: `TOOLKIT/scripts/install.ps1 -Action uninstall`. Files you edited are kept unless you force removal (a backup is made).
Files replaced with force are restored. Backups remain for you to delete.
Manual install: delete the files listed in the table above that you copied.

## Security
`dotnet restore`, `build`, `test`, `format` and analyzers can run code from a repository and its packages. Do not run them on code you do not trust.
See [docs/security.md](docs/security.md).

## Known limits
- Effect: only a 12-run experiment on one small repository, which showed no gain in task results. See [evaluation/](evaluation/README.md).
- Tested only on macOS (Intel). Windows, Linux and Windows PowerShell 5.1 are untested.
- Legacy non-SDK-style projects may not build with the `dotnet` CLI.
- A rule can be ignored by the model; review diffs and test results.

## Example
[examples/SampleShop](examples/SampleShop/README.md): a small .NET 10 solution used by the evaluation tasks.

## Issues and contributing
Open an issue on this repository with your OS, shell, Claude Code version, `dotnet --info` (remove private paths) and the script output.
Report security problems privately to the maintainer, not in a public issue.
See [CONTRIBUTING.md](CONTRIBUTING.md). Design background: [docs/design-decisions.md](docs/design-decisions.md), [docs/research-notes.md](docs/research-notes.md).

## License
[MIT](LICENSE). No third-party files are included. NuGet packages used by the sample are downloaded on restore under their own licenses.
