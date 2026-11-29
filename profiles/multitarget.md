# Profile: multi-targeted repository

- Read `TargetFrameworks` before editing; an API available on one target may be missing on another.
- Follow the existing conditional style (`#if NET48`, `NET8_0_OR_GREATER`, conditional `ItemGroup`s).
- Build every target. State which targets were tested and which only compiled or were not built (missing SDK, OS or workload).
- Never remove or add a target framework unless asked.
