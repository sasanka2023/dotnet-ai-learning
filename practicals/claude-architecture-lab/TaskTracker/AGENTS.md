# TaskTracker

## Stack
ASP.NET Core minimal API, xUnit tests, EF Core with SQLite.

## Commands
- Build: `dotnet build`
- Test: `dotnet test`
- Format: `dotnet format`

## Structure
- `src/TaskTracker.Api/` endpoints, DTOs, validation
- `tests/TaskTracker.Tests/` xUnit tests

## Conventions
- One endpoint group per feature (`TaskEndpoints.cs`).
- Records for request/response DTOs.
- Never return EF entities directly from an endpoint.