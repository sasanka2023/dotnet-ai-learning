---
title: AGENTS.md vs CLAUDE.md
topic: foundations / project instructions for AI coding agents
source: Claude Code session (Q&A), TaskTracker practical lab
created: 2026-12-12
status: draft
last-reviewed:
tags: [claude-code, agents-md, claude-md, project-instructions]
---

# AGENTS.md vs CLAUDE.md

## Summary
Both files do the same job: project instructions for an AI coding agent. The difference is **which tools read them**. Claude Code reads CLAUDE.md. AGENTS.md is a tool-neutral convention that Claude Code does not read on its own, so it is imported from CLAUDE.md.

## Notes

### The difference

| | CLAUDE.md | AGENTS.md |
|---|---|---|
| Read by | Claude Code | An open, tool-neutral convention used by Codex, Cursor, Copilot, Gemini CLI and others |
| Claude-specific features | Yes: subagents, `@imports`, Claude's workflow rules | No: it should stay generic |
| Read by Claude Code automatically? | Yes | **No.** Claude Code looks for CLAUDE.md, so AGENTS.md has to be imported |

### How the TaskTracker lab uses them
The content is split by who it applies to:

- **AGENTS.md** holds shared facts any tool needs: the stack, the build/test/format commands, the folder structure, and the conventions (records for DTOs, never return EF entities).
- **CLAUDE.md** holds the Claude-specific parts: the code-reviewer subagent, "plan first if more than 2 files", and "never commit or push".
- The line `@AGENTS.md` in CLAUDE.md pulls the shared file in, so Claude sees both.

This is the recommended pattern. If someone later opens the project in Cursor or Codex, they read AGENTS.md and get the shared rules. The shared facts live in one place instead of being copied into each tool's file.

### Avoid duplication between the two
The first version of the lab repeated the `# TaskTracker` description, the Build/Test commands, and the "never commit or push" rule in both files (the rule even appeared twice inside CLAUDE.md). Duplicates have two costs:

- They use tokens on every turn (see [[Claude Code Memory Files, Tokens and Prompt Caching]]).
- When you edit one copy, the others can drift apart.

Rule of thumb:
- Shared facts (stack, commands, structure, conventions) go in **AGENTS.md only**.
- Claude-only behavior (subagents, planning rules, never-commit) goes in **CLAUDE.md only**.

> [!example] Claude example
> After the cleanup, CLAUDE.md no longer has its own `## Commands` section and has one "never commit or push" line instead of two. Commands exist only in AGENTS.md, and Claude still sees them through `@AGENTS.md`.

## Practical: permissions vs hooks (TaskTracker lab)

### Keeping a password out of appsettings.json
The request was to put a dummy password in `appsettings.json`. The project rules say never put secrets in any file, so the file was created without it. For development, use user-secrets (needs a `.csproj` first):

```powershell
cd src/TaskTracker.Api
dotnet user-secrets init
dotnet user-secrets set "Password" "<value>"
```

The app reads it with `builder.Configuration["Password"]`. User-secrets live in the Windows user profile, outside the repo. They are not encrypted and are for development only.

### Permissions and hooks are not the same
**Permissions decide which actions are allowed. Hooks run your own code when an action happens.** Both can be configured in `.claude/settings.json`.

| | Permissions | Hooks |
|---|---|---|
| Question it answers | "May Claude use this tool or command?" | "What should happen before or after it does?" |
| How it decides | Pattern match on tool name, command or path | Any logic you write in a script |
| Can it check file content? | No | Yes |
| Results | allow, ask, deny | Block, allow, or do something (format, log, notify) |

- Permission example: `deny: Bash(git push *)`. No script needed.
- Hook example: `block-secret.ps1` looks **inside** the text being written for keys or passwords. A permission rule can't do that.

Use permissions for simple "never run this" or "always ask" rules. Use hooks when the decision depends on content, or when something should run automatically.

### Why the hook did not work
| # | Problem | State |
|---|---|---|
| 1 | `settings.json` ran `block-secrets.ps1`, but the file is `block-secret.ps1` | Fixed |
| 2 | The pattern caught `Password=` but not the JSON form `"Password": "..."` | Fixed, pattern tested with `grep` only |
| 3 | PowerShell refuses to run the script: "running scripts is disabled on this system" | **Not fixed**, so the hook still blocks nothing |

A possible fix for 3 is adding `-ExecutionPolicy Bypass` to the hook command. It relaxes the restriction for that one process only. I decided not to add it for now.

### Lessons
- For a `PreToolUse` hook, **exit code 2 blocks**. Exit code 1 (a script that fails to start) does not, so a broken hook fails silently and lets the action through.
- **Test a hook** with sample input after writing it. Check that bad input gives exit 2 and good input gives exit 0.
- A hook only covers its `matcher`. `Edit|Write` does not cover a file written through a shell command.

## Questions
- Does Claude Code now read AGENTS.md natively? (this was true when written, but check the current Claude Code docs, as it may change)
