Agentic Loop

![[Claude Code Anatomy 2026-12-15 21.56.59.excalidraw]]

Context Window 
this is better idea  /compact focus on [the key changes ] 
for free 60% - 70% capacity
dont wait for auto compact

Claude Permission and safety model

![[Claude Code Anatomy 2026-12-17 00.27.09.excalidraw]]


Anatomy of Claude folder structure
![[WhatsApp Image 2026-12-17 at 08.31.44.jpeg]]

Good CLAUDE.md like
-----------------------------------------------
# Acme API

ASP.NET Core 10 Web API with Clean Architecture.

## Commands

dotnet build src/Acme.sln          # Build
dotnet test tests/Acme.Tests/      # Run tests (xUnit)
dotnet format src/Acme.sln         # Format code
dotnet ef database update           # Apply migrations

## Architecture

- Clean Architecture: Api → Application → Domain → Infrastructure
- Minimal APIs with endpoint classes in `src/Api/Endpoints/`
- MediatR for CQRS: commands in Application/Commands/, queries in Application/Queries/
- EF Core 10 with PostgreSQL

## Key Paths

| What | Where |
|------|-------|
| Endpoints | `src/Api/Endpoints/` |
| Domain entities | `src/Domain/Entities/` |
| EF migrations | `src/Infrastructure/Persistence/Migrations/` |
| Integration tests | `tests/Acme.IntegrationTests/` |

## Conventions

- Use Scalar for API docs (not Swagger)
- Return `Results<Ok<T>, NotFound, ValidationProblem>` from endpoints
- All handlers take `CancellationToken` as last parameter
- Use FluentValidation for request validation
- Never expose stack traces to the client

## Watch Out For

- Tests use a real PostgreSQL via Testcontainers, not mocks
- Strict TypeScript in the React frontend: no unused imports
- The `src/Shared/` project is referenced by both Api and Workers - changes there affect both

-------------------------------------------------------------------------------------

this claude will survive after /compact only conversation data some lose
you can use pull personal references files using @ syntax


![[Claude Code Anatomy 2026-12-19 11.22.33.excalidraw]]


![[WhatsApp Image 2026-12-19 at 11.45.09.jpeg]]

SKILL.md format
![[Claude Code Anatomy 2026-12-19 12.24.11.excalidraw]]

---
name: fix-issue
description: Investigate and fix a GitHub issue. Use when the user mentions
  an issue number or asks to fix a bug from GitHub.
argument-hint: [issue-number]
allowed-tools: Read Edit Write Grep Glob Bash
---

# /fix-issue - Investigate and Fix a GitHub Issue

## Step 1: Understand the Issue

!`gh issue view $ARGUMENTS --json title,body,labels,comments`

## Step 2: Reproduce

Based on the issue description, identify the failing behavior.
Run the relevant test suite to see if there's already a failing test:

dotnet test --filter "Category=Integration" --verbosity normal

## Step 3: Find the Root Cause

Trace the issue through the codebase. Don't just fix the symptom -
understand why it's happening.

## Step 4: Fix and Test

1. Implement the fix with minimal changes
2. Write a test that would have caught this issue
3. Run the full test suite to check for regressions
4. Verify the fix against the original issue description

## Step 5: Summary

Report what you found, what you changed, and what test you added.

------------------------------------------------------------------------
we useed , commands before the skills but thats for use to simple tasks

Agents
.claude/agents


![[Claude Code Anatomy 2026-12-19 17.03.46.excalidraw]]



when claude use agents , it worked on separate context window and then return its works to main session after that with its findings as summary

Docs folder

.claude/docs

holding reference documents

This is the real insight. Without a docs folder, every skill that needs coding standards would have its own copy of “use file-scoped namespaces, prefix interfaces with I, async methods end with Async.” When you update a convention, you’d have to update it in every skill that references it.

With docs, the coding standard lives in one place. Skills reference it:
### Step 3: Check Against Standards
Read .claude/docs/coding-standards.md for the team's quality bar.

one source of truth, referenced by many skills

--------------------------------------
settings.json  permissions and guardrails

you can mention which permissions allow which are deny in this configurations and also
setting environment variables , select model , effort level , 