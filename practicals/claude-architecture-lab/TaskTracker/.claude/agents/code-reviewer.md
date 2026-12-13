---
name: pre-commit-check
description: Check the working tree before I commit.
disable-model-invocation: true
---
Current changes:
!`git status --short`
!`git diff --stat`

1. Run `dotnet build` and `dotnet test`.
2. Use the code-reviewer subagent on the changed files.
3. Give me a short go / no-go list. Do not commit.