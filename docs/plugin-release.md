# Releasing the `dotnet-csharp` plugin

Checked against the Claude Code documentation on 2026-12-07. The repository answers 404 to anonymous requests, so
others cannot add it yet. Nothing has been tagged or released.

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

## Rolling back

Clone the repository into a separate folder, check out the earlier commit (`96e6a88` is 0.1.0, `389e113` is 0.2.0),
uninstall the plugin, remove the `dotnet-toolkit` marketplace, add the clone's folder as the marketplace and install
again. A folder marketplace is read in place, so keep the clone.

## Pre-submission checklist

- [ ] The repository is public and the submitting GitHub account has push access; the Claude GitHub App is installed.
- [ ] A paid claude.ai plan with permission to submit (Team and Enterprise: an Owner or a delegated role).
- [ ] `claude plugin validate plugins/dotnet-csharp --strict` passes; run the portal's Validate step too.
- [ ] Name, version, description, author and URLs are what the owner wants published.
- [ ] Icon (optional; a warning without it): a square PNG, 512 to 2048 px, at `.claude-plugin/icon.png`. It can only be set the first time the plugin is saved or submitted.
- [ ] No scripts or eval cases inside the plugin folder: the portal blocks them for organizations that are not Verified. Cases are in `evaluation/plugin-evals/`.
- [ ] `LICENSE` and the copyright holder are confirmed by the owner.
- [ ] No secrets, personal data, `.DS_Store`, symlinks or binaries in the plugin directory.
- [ ] The README describes everything the plugin runs, sends or fetches (currently nothing).
- [ ] Surfaces claimed in the README have been tested.
- [ ] The [Software Directory Policy](https://claude.com/docs/plugins/submit) linked from the guide has been read and accepted.

Reviewer-facing description:

> One skill and one read-only review agent that guide Claude through C#/.NET engineering tasks: inspect the repository's real SDK and
> commands, keep changes scoped, verify, and report what was not run. No hooks, MCP servers or network access; no scripts.

## Status (2026-12-07)

| Status | State |
|---|---|
| Structurally valid | Yes (`validate --strict`); the directory profile warns about the missing icon |
| Locally installable | Yes, from a folder marketplace |
| Behaviorally evaluated | Partly: 6 cases, 3 runs each; `dotnet` builds for two cases only |
| Distribution-ready | No: repository not publicly readable |
| Submitted or listed | No |
| Approved or endorsed | No |

## Evaluation (2026-12-07, version 0.3.0)

```bash
bash evaluation/plugin-eval.sh --allow-tools Edit --model sonnet --runs 3 -j 4
```

Claude Code 2.1.332, Sonnet, default judge (Haiku), no shell inside the runs. Time and cost are per-run means, with / without.

| Case | Score with / without | Skill loaded by itself | Seconds | USD |
|---|---|---|---|---|
| `bug-fix` | 1.00 / 1.00 | 2 of 3 (0.2.0: 0 of 3) | 13 / 13 | 0.041 / 0.034 |
| `aspnet-review` | 0.33 / 0.33 | 3 of 3 (0.2.0: 2 of 3) | 22 / 20 | 0.056 / 0.038 |
| `legacy-target` | 1.00 / 0.67 | 3 of 3 | 17 / 11 | 0.048 / 0.033 |
| `performance` | 1.00 / 0.83 | 3 of 3 | 19 / 19 | 0.058 / 0.041 |
| `model-inference` | 1.00 / 0.00 | 3 of 3 | 23 / 22 | 0.060 / 0.041 |
| `unrelated-python` | 1.00 / 1.00 | 0 of 3, as intended | 6 / 5 | 0.031 / 0.029 |

- The edits from each run were replayed and built with SDK 10.0.404. `legacy-target`: 3 of 3 compile with the plugin,
  0 of 3 without (`CS1503`, a `string.Split` overload that `netstandard2.0` lacks). `bug-fix`: 6 of 6 behave correctly.
- `aspnet-review` is inconclusive. With 0.2.0 it scored 1.00 in both arms the same day; the rerun scored 0.33 in both,
  also with a Sonnet judge. The two failing replies read (one per arm) report both planted defects and add further
  findings, which the rubric's "without padding" clause may be rejecting. The rubric was not changed.
- The plugin costs more per run. Three runs per cell is a small sample.
- No case measures when Claude delegates to `dotnet-reviewer` on its own.
