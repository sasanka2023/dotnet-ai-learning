---
paths: ["src/**/*.cs"]
---
# API rules
- Validate every request DTO before using it.
- Return `TypedResults` (e.g. `TypedResults.NotFound()`), not raw objects.
- Async all the way: no `.Result` or `.Wait()`.