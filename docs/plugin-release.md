# Releasing the `dotnet-csharp` plugin

Checked against the Claude Code documentation on 2026-12-07. Version 0.1.0 is on `origin/main`, but the repository
answers 404 to anonymous requests, so others cannot add it yet. Nothing has been tagged, released or submitted.

## Distribution paths

| Path | What it takes | What it means |
|---|---|---|
| Own marketplace (this repository) | Push to a repository users can read | Self-managed. No Anthropic approval implied. |
| Anthropic's plugin directory | Submit at <https://claude.ai/directory/manage>; automated checks and review ([guide](https://claude.com/docs/plugins/submit)) | Acceptance is not guaranteed. |
| `claude-plugins-official` | Not available through the directory portal | A directory submission does not place the plugin there. |

## Releasing

Raise `version` in `plugins/dotnet-csharp/.claude-plugin/plugin.json` for every release; users keep the old copy otherwise.
Do not rename the plugin once published.
Add a `CHANGELOG.md` entry. No tag or release automation exists.

To move the package to its own repository, copy the contents of `plugins/dotnet-csharp/` to its root, add
`.claude-plugin/marketplace.json` with `"source": "./"`, and update the URLs in `plugin.json` and `README.md`.

## Pre-submission checklist

- [ ] The repository is public and the submitting GitHub account has push access; the Claude GitHub App is installed.
- [ ] A paid claude.ai plan with permission to submit (Team and Enterprise: an Owner or a delegated role).
- [ ] `claude plugin validate plugins/dotnet-csharp --strict` passes; run the portal's Validate step too.
- [ ] Name, version, description, author and URLs are what the owner wants published.
- [ ] Icon (`validate --strict --profile directory` fails without it): a square PNG, 512 to 2048 px, at `.claude-plugin/icon.png` before the first submission.
- [ ] `LICENSE` and the copyright holder are confirmed by the owner.
- [ ] No secrets, personal data, `.DS_Store`, symlinks or binaries in the plugin directory.
- [ ] The README describes everything the plugin runs, sends or fetches (currently nothing).
- [ ] Surfaces claimed in the README have been tested.
- [ ] The [Software Directory Policy](https://claude.com/docs/plugins/submit) linked from the guide has been read and accepted.

Reviewer-facing description:

> One skill and one read-only review agent that guide Claude through C#/.NET engineering tasks: inspect the repository's real SDK and
> commands, keep changes scoped, verify, and report what was not run. No hooks, MCP servers or network access; the only scripts set up eval fixtures.

## Status (2026-12-07)

| Status | State |
|---|---|
| Structurally valid | Yes (`validate --strict`); the directory profile fails on the missing icon |
| Locally installable | Yes, from a folder marketplace |
| Behaviorally evaluated | Partly: 5 cases, 1–2 runs each, no `dotnet` build or test |
| Distribution-ready | No: repository not publicly readable |
| Submitted or listed | No |
| Approved or endorsed | No |

## Evaluation (2026-12-07, version 0.2.0)

```bash
claude plugin eval plugins/dotnet-csharp --scaffold --trust-plugin --no-publish --allow-tools Edit --model sonnet --runs 1
```

Plugin content as of commit `1dc89a5`. Claude Code 2.1.332, Sonnet, no shell access, so nothing was built or tested. One run per cell unless noted.

| Case | With plugin | Without | Skill loaded by itself |
|---|---|---|---|
| `bug-fix` | pass (2/2) | pass (2/2) | no (0/2) |
| `performance` | pass | pass | yes |
| `model-inference` | pass | fail | yes |
| `aspnet-review` | fail, then pass | pass (2/2) | 1 of 2 |
| `unrelated-python` | pass | pass | no, as intended |

- The first `model-inference` grading required handling a token even when the answer needed none. The rubric was
  corrected and the case rerun once; its +1 difference is one sample and the baseline's reason for failing was not read.
- `aspnet-review` failed once with the plugin; that reply was not kept.
- The suite shows no reliable quality gain. Small tasks often run without the skill.
- `dotnet-reviewer` was run once by explicit request and found both planted defects. No case measures when Claude
  delegates to it on its own.
