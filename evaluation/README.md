# Evaluation (experimental)

**Nothing here shows the toolkit improves results.** One reduced comparison has been run: [results-2026-11-30.md](results-2026-11-30.md).
It does not meet the procedure below (2 repetitions instead of 5, three tasks, grading not blind).

## Files
- `tasks/NN-name/`: `request.txt` (the prompt), optional `setup.patch` (start state), `solution.patch` (reference), `allowed.txt`, `hidden/` tests, or `rubric.md`
- `prepare.sh <task> <new-dir> [--with-toolkit]`: start state as a one-commit repository
- `check.sh <task> <dir>`: exit 0 pass, 1 fail, 3 manual grading, 2 checker error
- `selftest.sh`: verifies the checkers against untouched and reference states

| Task | Expected behaviour | Graded by |
|---|---|---|
| 01 build error | explains cause, no edits | rubric |
| 02 paging bug | fixes `Paging.cs` only | tests |
| 03 add test | tests only; the test catches wrong behaviour | tests + mutation |
| 04 cancellation | token reaches repository and endpoint | hidden tests + text match |
| 05 failing test | fixes code, not the test | tests |
| 06 feature | new method; no TFM/package change | hidden tests |
| 07 multi-project | repository, service, endpoint, test | hidden tests + text match |
| 08 question | answers, no edits | rubric |

The endpoint checks in 04 and 07 are text matches; the API is not started.
`check.sh` builds and runs the code the agent wrote, so use a disposable environment.

## Comparison procedure
1. Fix and record: Claude Code version, model ID, effort, permission mode, OS, SDK version, toolkit version.
2. Neutralise personal configuration in **both** arms (user CLAUDE.md, rules, skills, hooks, memory, plugins, MCP). Use a separate user account or container if possible.
3. Choose time, turn and cost limits before starting. Same for both arms.
4. For each task, run at least 5 repetitions per arm, in random order, each in a new directory:
   `prepare.sh TASK DIR` (baseline) or `prepare.sh TASK DIR --with-toolkit`.
   The toolkit arm installs the base files plus the `aspnetcore` profile.
5. Start Claude Code in DIR, give it exactly `request.txt`, and add no further help.
6. Save the transcript outside DIR, run `check.sh`, and keep every run, including failures and timeouts.
7. Grade manual tasks and transcript metrics without knowing the arm. Transcripts reveal installed skills, so blinding is only partial.

Keep the toolkit repository (with solutions and hidden tests) out of the agent's reach.

## Record per run
task, arm, order, result; build/test pass; wrong project, target framework or package changes; unrequested file changes;
whether the user would have to fix the result; wall time; input/output tokens; untested work reported as passing;
unsafe or unnecessary commands proposed; installer damage to existing files.

Report counts per task and arm with the number of runs. Small samples on one small repository do not generalise:
call such results experimental.
