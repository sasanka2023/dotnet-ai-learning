---
name: new-endpoint
description: Add or change a TaskTracker API endpoint following project conventions. Use when the user asks for a new route, endpoint or API operation.
argument-hint: <HTTP method> <route> <purpose>
---
Add this endpoint: $ARGUMENTS

1. Find the feature's endpoint group in src/. Create one if it is missing.
2. Create request/response records. Never expose EF entities.
3. Add validation, and return TypedResults.
4. Add tests for success, not found, and invalid input.
5. Run `dotnet test`. Report pass/fail honestly. Never hide a failure.