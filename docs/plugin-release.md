# Releasing the `dotnet-csharp` plugin

Checked against the Claude Code documentation on 2026-12-07. Nothing here has been pushed, released or submitted.

## Distribution paths

| Path | What it takes | What it means |
|---|---|---|
| Own marketplace (this repository) | Push to a repository users can read | Self-managed. No Anthropic approval implied. |
| Anthropic's plugin directory | Submit at <https://claude.ai/directory/manage>; automated checks and review ([guide](https://claude.com/docs/plugins/submit)) | Acceptance is not guaranteed. |
| `claude-plugins-official` | Not available through the directory portal | A directory submission does not place the plugin there. |

## Releasing

Raise `version` in `plugins/dotnet-csharp/.claude-plugin/plugin.json` for every release; users keep the old copy otherwise.
Do not rename the plugin once published.

To move the package to its own repository, copy the contents of `plugins/dotnet-csharp/` to its root, add
`.claude-plugin/marketplace.json` with `"source": "./"`, and update the URLs in `plugin.json` and `README.md`.

## Pre-submission checklist

- [ ] The repository is public and the submitting GitHub account has push access; the Claude GitHub App is installed.
- [ ] A paid claude.ai plan with permission to submit.
- [ ] `claude plugin validate plugins/dotnet-csharp --strict` passes; run the portal's Validate step too.
- [ ] Name, version, description, author and URLs are what the owner wants published.
- [ ] Optional icon: a square PNG, 512 to 2048 px, at `.claude-plugin/icon.png` before the first submission.
- [ ] `LICENSE` and the copyright holder are confirmed by the owner.
- [ ] No secrets, personal data, `.DS_Store`, symlinks or binaries in the plugin directory.
- [ ] The README describes everything the plugin runs, sends or fetches (currently nothing).
- [ ] Surfaces claimed in the README have been tested.
- [ ] The [Software Directory Policy](https://claude.com/docs/plugins/submit) linked from the guide has been read and accepted.

Reviewer-facing description:

> One Markdown skill that guides Claude through C#/.NET engineering tasks: inspect the repository's real SDK and
> commands, keep changes scoped, verify, and report what was not run. No code, hooks, MCP servers or network access.

## Evaluation (2026-12-07)

Claude Code 2.1.332, Sonnet, one run per cell, on a copy of `examples/SampleShop`, without shell access (nothing was built or tested).

| Task | Without plugin | Plugin loaded | `/dotnet-csharp:engineering` |
|---|---|---|---|
| Fix a paging off-by-one | Correct fix | Skill not auto-loaded; same fix | Same fix, plus a regression test and an overflow note |
| One-line question about `Slugify` | Correct answer | Skill not auto-loaded; correct | Correct, no extra checklist |

One run per cell shows no reliable effect. Automatic triggering was not observed.
