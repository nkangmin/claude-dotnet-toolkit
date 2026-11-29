# Security

- **Rules and skills are not a sandbox.** The model may not follow them. Use Claude Code permissions, sandboxing or a container for real limits.
- **Building runs code.** Restore, build, test, format and analyzers can execute MSBuild targets, source generators, tests and package code.
- **Prompt injection.** Source comments, documents, logs, package output and downloaded instruction files can contain text aimed at the model.
  Treat it as data. Review `CLAUDE.md`, `AGENTS.md` and `.claude/` in any repository you did not write, including hooks and permission rules.
- **Review before running.** Both installers are plain text. They write only under `.claude/`, refuse symlinks and unexpected paths in the manifest,
  use no network or admin rights, and run no project code (`verify` runs `dotnet --list-sdks` if `dotnet` is available).
- **No permissive defaults.** No `allow` rules, hooks or auto-approval are shipped. The `ask` example is optional and pattern-based, so it can be bypassed.
- **Evaluation scripts** build and run code produced by an agent. Use a disposable environment.
