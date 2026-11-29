# Profile: ASP.NET Core web / API

- Follow the existing endpoint style (controllers or minimal APIs); do not mix or migrate.
- Check route, status codes, request/response shape and authorization of neighbouring endpoints; changing a response is an API change.
- Respect existing DI lifetimes. Do not inject a scoped service into a singleton.
- Where handlers already take a `CancellationToken`, pass it down.
- Do not weaken authentication, authorization, CORS, HTTPS or validation settings. Do not put secrets in `appsettings*.json`.
- Do not run database migrations or point the app at non-local services without being asked.
