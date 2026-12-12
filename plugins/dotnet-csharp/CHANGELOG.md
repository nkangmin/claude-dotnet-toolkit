# Changelog

## 0.3.4 (2026-12-12, not tagged)

- Reworded remaining command and config-file mentions after the directory's automatic content check refused 0.3.3. Behavior is unchanged.

## 0.3.3 (2026-12-12, not tagged)

- Reworded dotted names, package-manager and setup words in the plugin's text after the directory's automatic content check refused 0.3.2. Behavior is unchanged.

## 0.3.2 (2026-12-12, not tagged)

- Reworded commands, file names and addresses in the plugin's text to meet the plugin directory's content rules; install and update steps now live in the repository's top-level README. Behavior is unchanged.

## 0.3.1 (2026-12-08, not tagged)

- Moved the eval cases and their setup scripts out of the plugin folder, which the plugin directory requires.
- Moved the rollback steps to the maintainer notes.

The skill and agent are unchanged.

## 0.3.0 (2026-12-07, not tagged)

- Changed the skill description so it loads more often on small C# fixes; automatic loading behaves differently.
- The skill now also checks package versions, hosting model, deployment limits, security, privacy and observability.
- Performance guidance covers pipelines, `ValueTask`, caching and Native AOT.
- Added the `legacy-target` eval case.

No action is needed to upgrade.

## 0.2.0 (2026-12-07, on `main`, not tagged)

- Added the read-only `dotnet-reviewer` agent.
- Changed the skill description, so automatic loading behaves differently.
- Small additions to the implementation, performance and model guidance.
- Added an eval suite under `evals/`.

No action is needed to upgrade.

## 0.1.0 (2026-12-07)

- First version: the `engineering` skill and its three references.
