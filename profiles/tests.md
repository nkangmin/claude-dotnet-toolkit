# Profile: test-focused repository

- Use the test framework, assertion library, naming and fixture style already present; add none.
- A new test should fail without the behaviour it covers. Say whether you checked that.
- Do not delete, skip, loosen or add retries to tests to get a green run.
- Avoid dependence on time, order, network or machine state; follow the project's existing fakes.
- Report executed, failed and skipped counts, not just the exit code.
