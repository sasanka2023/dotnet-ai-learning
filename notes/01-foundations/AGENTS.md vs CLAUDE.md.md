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

## Questions
- Does Claude Code now read AGENTS.md natively? (this was true when written, but check the current Claude Code docs, as it may change)
