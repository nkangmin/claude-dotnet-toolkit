# Stage 1: build settings and analyzers

Add only what is missing; never overwrite existing values.

`Directory.Build.props` (repository root):
```xml
<PropertyGroup>
  <Nullable>enable</Nullable>
  <AnalysisLevel>latest</AnalysisLevel>
  <AnalysisMode>Recommended</AnalysisMode>
  <EnforceCodeStyleInBuild>true</EnforceCodeStyleInBuild>
</PropertyGroup>
```
- `Nullable` on a codebase without it can add many warnings: ask first, or enable project by project.
- Do not turn on `TreatWarningsAsErrors` until the warning count is zero.
- Central package management (`Directory.Packages.props` with `ManagePackageVersionsCentrally`): keep every resolved version identical. If projects disagree on a version, ask.
- `global.json`, artifacts output (`UseArtifactsOutput`): they change tooling or output paths. Ask; check CI and scripts first.

New analyzer warnings are expected here. Report the count by rule ID; do not fix them all in this stage.
