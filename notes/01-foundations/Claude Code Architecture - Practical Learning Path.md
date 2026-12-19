---
title: Claude Code Architecture - Practical Learning Path
topic: Claude Code project setup
source: Written by Claude. Facts checked against https://code.claude.com/docs on 2026-12-08
created: 2026-12-08
status: draft
last-reviewed:
tags: [claude-code, architecture, practical, guardrails]
---

# Claude Code Architecture: Practical Learning Path

## Summary
A step-by-step path where each phase adds one Claude Code component to the **same sample project**. At the end you have a complete, well-reasoned `.claude` setup and you know *why* every file exists.

- **Where you practice:** `practicals/claude-architecture-lab/TaskTracker/` (outside `notes/`)
- **Sample project:** "TaskTracker", a small ASP.NET Core API for tasks. Phases 0-9 only need Markdown and JSON files. Real C# code appears only in Phase 10, and you decide when that happens (your learning repo says "no code yet").

> [!warning] Honest note
> There is no single official "world best" Claude folder architecture. Anthropic publishes **principles** (in the best-practices doc), not one fixed layout. This path builds a layout from those principles:
> 1. Tell Claude what it can't see from the code.
> 2. Give Claude a way to check its own work (tests).
> 3. Keep `CLAUDE.md` short. Put detail in rules and skills.
> 4. Use hooks, permission rules and the sandbox for anything that must **never** happen. `CLAUDE.md` is only guidance.
> 5. Use subagents for investigation and independent review.
> 6. Manage context: `/clear` between tasks, `/compact`, `/rewind`.
>
> Source: https://code.claude.com/docs/en/best-practices

## The final architecture (where you are going)
```text
TaskTracker/
├── AGENTS.md                  # Phase 2: project facts for ANY AI tool
├── CLAUDE.md                  # Phase 1: Claude-specific instructions (imports AGENTS.md)
├── CLAUDE.local.md            # Phase 1: your personal notes (gitignored)
├── .mcp.json                  # Phase 8: external tools (shared with team)
├── docs/
│   └── architecture.md        # Phase 1: detail Claude reads only when needed
├── .claude/
│   ├── settings.json          # Phase 4: shared permissions + hooks
│   ├── settings.local.json    # Phase 4: your machine-only settings (gitignored)
│   ├── rules/                 # Phase 3: topic rules, some only for certain paths
│   │   ├── security.md
│   │   ├── api.md
│   │   └── testing.md
│   ├── hooks/
│   │   └── block-secrets.ps1  # Phase 5: deterministic guardrail
│   ├── skills/                # Phase 6: repeatable procedures
│   │   ├── new-endpoint/SKILL.md
│   │   └── pre-commit-check/SKILL.md
│   └── agents/                # Phase 7: specialist helpers with own context
│       └── code-reviewer.md
├── src/                       # Phase 10 (your decision)
└── tests/                     # Phase 10 (your decision)
```

---

## Phase 0: How Claude Code works inside (the mental model)

### Goal
Understand what actually happens when you type a message. Every later phase builds on this.

### The logic
The model (Claude) has **no memory between calls**. It only sees one big block of text, the **context window**. Claude Code (the app, called the **harness**) builds that text for every turn:

```text
┌──────────────────────── context window (rebuilt and sent every turn) ────────────────────────┐
│ 1. Claude Code's system prompt (how to behave, how to use tools)                             │
│ 2. Tool definitions (Read, Edit, Bash, MCP tools...)                                         │
│ 3. Short list of skills + subagents: only NAME + DESCRIPTION                                 │
│ 4. CLAUDE.md files + rules without paths + auto memory index (MEMORY.md)                     │
│ 5. The conversation: your messages, Claude's replies, tool calls and tool results            │
└──────────────────────────────────────────────────────────────────────────────────────────────┘
```

**The agent loop:**
1. The model reads the whole context and writes a reply. The reply can contain a **tool call** (e.g. "Edit file X").
2. The **harness** (not the model) checks permissions and runs hooks, then executes the tool.
3. The tool result is added to the conversation.
4. Back to step 1, until the model answers without a tool call.

### The most important idea in this whole path
| Advice (the model reads it and *usually* follows it) | Enforced (the harness does it, the model cannot skip it) |
|---|---|
| CLAUDE.md, AGENTS.md | Permission rules (allow / ask / deny) |
| `.claude/rules/` | Hooks of type `command` |
| Skills, subagent instructions | Sandbox |
| Output styles | Managed (company) settings |

Instructions are text the model weighs. It is very good at following them, but not perfect, especially in a long context. If something must **never** happen (leaking secrets, pushing to main), enforce it on the right-hand side.

### Practical
1. Create the folder `practicals/claude-architecture-lab/TaskTracker/`.
2. Open a terminal **in that folder** and start `claude`.
3. Run `/context`. Look at how the context window is split up.
4. Run `/memory`. Check which CLAUDE.md files are loaded.

### The trap you will find (a real lesson)
Claude Code loads `CLAUDE.md` from the current folder **and every parent folder**. Your TaskTracker sits inside `dotnet-ai-learning/`, so your learning rules ("do not create code") load too. All CLAUDE.md files are **combined**; none of them replaces another.

You fix this in Phase 4 with the `claudeMdExcludes` setting. For now, just notice it in `/memory`.

### Connects to next
You now know CLAUDE.md is text placed in the context. Next you decide **what** text deserves that space.

---

## Phase 1: CLAUDE.md (project memory)

### Goal
Write a short `CLAUDE.md` that tells Claude only what it cannot work out from the code.

### The logic
- CLAUDE.md is loaded on **every** turn of every session, so every line costs context and attention.
- Long files get followed *less* reliably, because important rules get buried. The docs recommend **under 200 lines**.
- Good content: build/test commands, conventions that aren't obvious, "never do X", where things live.
- Bad content: things Claude can read from the code itself, long explanations, and outdated info.

### Where CLAUDE.md files can live (all combined, from root down to your folder)
| File | Who it's for | Shared in git? |
|---|---|---|
| `~/.claude/CLAUDE.md` | You, in all projects | No |
| `./CLAUDE.md` or `./.claude/CLAUDE.md` | The team, this project | Yes |
| `./CLAUDE.local.md` | You, this project only | No, add it to `.gitignore` yourself |
| `src/Something/CLAUDE.md` | Loaded **only** when Claude touches files in that folder | Yes |

### Imports keep it short
`@docs/architecture.md` inside CLAUDE.md pulls that file in. Imports work up to 4 levels deep. Use them for detail that belongs elsewhere.

> [!tip] Imports vs on-demand reading
> An `@import` loads the file **every session**. If Claude only needs the detail sometimes, write "See docs/architecture.md for the layer diagram" instead. Claude reads the file only when it needs to.

### Practical
For now, create a first `CLAUDE.md` with only a few lines. Phase 2 moves most of it into AGENTS.md.
```markdown
# TaskTracker

ASP.NET Core minimal API for managing tasks.

## Commands
- Build: `dotnet build`
- Test: `dotnet test`

## Never
- Never commit or push. I do that.
- Never put secrets in any file.

For the layer diagram, see docs/architecture.md.
```
Also create `CLAUDE.local.md` with something personal, e.g. "Explain .NET-AI concepts briefly when relevant, I'm learning."

### Check
Run `/memory` and confirm both files are loaded. Ask Claude: *"What is the test command and what must you never do?"*

### Connects to next
If your team also uses another AI tool (Copilot, Cursor, Codex), it can't read CLAUDE.md. That's Phase 2.

---

## Phase 2: AGENTS.md (one source of truth for all AI tools)

### Goal
Move tool-neutral project facts into `AGENTS.md`, and keep only Claude-specific instructions in `CLAUDE.md`.

### The logic
- `AGENTS.md` is an open convention that many AI coding tools read.
- Claude Code reads `AGENTS.md` natively, **but only when no CLAUDE.md exists** in the folder or its parents.
- You will have both files, so the recommended pattern is: `CLAUDE.md` imports `@AGENTS.md`, then adds Claude-only lines.
- Avoid symlinks on Windows. They don't work well there, and Claude's Edit/Write tools refuse to write through them.

### Practical
`AGENTS.md`: facts any AI (or a new developer) needs:
```markdown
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
```
`CLAUDE.md`, now Claude-only:
```markdown
@AGENTS.md

## How to work with me (Claude-specific)
- For changes touching more than 2 files, plan first and show me the plan.
- After code changes, run `dotnet test` and report the result honestly.
- Before suggesting a commit, use the code-reviewer subagent.
- Never commit or push. I do that.
```

### Check
Run `/memory` and confirm AGENTS.md comes in through CLAUDE.md. Ask *"What's the stack?"*, and the answer should come from AGENTS.md.

### Connects to next
Some conventions only matter for certain files, e.g. test rules for test files. Loading them every session wastes context. That's Phase 3.

---

## Phase 3: `.claude/rules/` (topic rules, loaded only when relevant)

### Goal
Split conventions into small topic files. Make some load **only** when Claude works on matching files.

### The logic
- A rule file **without** `paths:` loads at startup, like CLAUDE.md. Use this for always-true rules such as security.
- A rule file **with** `paths:` loads only when Claude reads or edits a matching file. This saves context and keeps the rule close to the work.
- `paths` is the only frontmatter field rules support.

### Practical
`.claude/rules/security.md`, always loaded:
```markdown
# Security rules
- Never hard-code connection strings or keys. Use user-secrets or environment variables.
- Never log request bodies that may contain personal data.
```
`.claude/rules/api.md`, only for API code:
```markdown
---
paths: ["src/**/*.cs"]
---
# API rules
- Validate every request DTO before using it.
- Return `TypedResults` (e.g. `TypedResults.NotFound()`), not raw objects.
- Async all the way: no `.Result` or `.Wait()`.
```
`.claude/rules/testing.md`, only for tests:
```markdown
---
paths: ["tests/**/*.cs"]
---
# Testing rules
- Name tests `Method_Scenario_ExpectedResult`.
- One behavior per test. Arrange / Act / Assert.
```

### Check
Start a fresh session and run `/context all`. Only `security.md` should be listed. Ask Claude to read any file under `tests/`, then check again: `testing.md` should now be loaded.

### Connects to next
Rules are still **advice**. Next, you add things the harness **enforces**.

### Collectibles
![[WhatsApp Image 2026-12-12 at 21.10.11.jpeg]]
---

## Phase 4: Settings and permissions (the first real guardrails)

### Goal
Decide what Claude may do without asking, what needs your approval, and what is blocked completely.

### The logic
- Permission rules are checked by the **harness** before a tool runs. The model can't talk its way past a deny rule.
- Order: **deny first, then ask, then allow.** The first match wins.
- Settings files, from highest priority: managed (company) > command line > `settings.local.json` > `settings.json` > `~/.claude/settings.json`. List values like `permissions.allow` are **merged** across files.
- `settings.json` is shared with the team. `settings.local.json` is for your machine only. Claude Code adds it to your global git excludes when **it** creates the file. If you create it by hand, add it to `.gitignore` yourself.

### Practical
`.claude/settings.json`, shared:
```json
{
  "permissions": {
    "allow": ["Bash(dotnet build *)", "Bash(dotnet test *)", "Bash(dotnet format *)",
              "Bash(git status)", "Bash(git diff *)"],
    "ask":   ["Bash(dotnet add package *)", "Bash(git commit *)"],
    "deny":  ["Read(./.env)", "Read(./**/secrets.json)", "Bash(git push *)"]
  }
}
```
`.claude/settings.local.json`, your machine only. This fixes the Phase 0 trap:
```json
{
  "claudeMdExcludes": ["**/dotnet-ai-learning/CLAUDE.md"]
}
```
> [!info] Why `claudeMdExcludes` goes in the local file
> The nesting problem only exists on **your** machine, because TaskTracker sits inside your learning repo. A teammate cloning TaskTracker alone wouldn't have it. Machine-specific settings belong in `settings.local.json`.

### Check
- Run `/memory` and confirm the learning-repo CLAUDE.md is gone.
- Run `/permissions` and look at your rules.
- Ask Claude to "show me .env". It should be refused by the harness, not just declined politely.
![[WhatsApp Image 2026-12-13 at 11.45.05.jpeg]]

> [!warning] Limit
> Rules that match Bash commands are pattern matches, and a clever command can sometimes slip past them. For strong isolation, the docs point to the **sandbox** (`/sandbox`). The sandbox supports macOS, Linux and WSL2, so on Windows you would need WSL2.

### Connects to next
Permissions say yes or no to a tool. Sometimes you need **logic**: "block an edit if the file content contains a key". That's hooks.

---

## Phase 5: Hooks (deterministic guardrails and automation)

### Goal
Run your own script at fixed moments in Claude's work, for example before every file edit.

### The logic
- A hook is a command the **harness** runs at a lifecycle event (`PreToolUse`, `PostToolUse`, `UserPromptSubmit`, `Stop`, `SessionStart` and more).
- The script receives JSON on **stdin**, e.g. which tool is about to run and with what input.
- **Exit code 2** on `PreToolUse` **blocks** the tool. Your stderr text goes back to Claude as the reason, so Claude can adjust.
- Exit code 2 does **not** block `PostToolUse`, because the tool has already run. Use `PostToolUse` for automation (formatting, logging), not for blocking.
- Hooks of type `command` don't depend on the model. They run every time, the same way.

### Practical
`.claude/hooks/block-secrets.ps1`:
```powershell
$data = [Console]::In.ReadToEnd() | ConvertFrom-Json
$path = $data.tool_input.file_path
$text = "$($data.tool_input.content)$($data.tool_input.new_string)"

if ($path -match '\.env$|secrets\.json$') {
    [Console]::Error.WriteLine("Blocked: secrets files are off-limits.")
    exit 2
}
if ($text -match 'sk-[A-Za-z0-9]{20,}|Password=') {
    [Console]::Error.WriteLine("Blocked: content looks like a secret. Use user-secrets.")
    exit 2
}
exit 0
```
Add this to `.claude/settings.json`, next to `permissions`:
```json
"hooks": {
  "PreToolUse": [
    {
      "matcher": "Edit|Write",
      "hooks": [
        { "type": "command",
          "command": "powershell -NoProfile -File .claude/hooks/block-secrets.ps1" }
      ]
    }
  ]
}
```
> [!question] Check on your machine
> I couldn't verify which shell runs hook commands on Windows, or whether the relative path works when Claude's working folder changes. If the hook doesn't fire, use an absolute path. The docs also mention a `$CLAUDE_PROJECT_DIR` variable. Run `/hooks` to see what's registered.

### Check
Ask Claude: *"Create appsettings.json with `Password=abc123` in the connection string."* The edit should be blocked, and Claude should explain the reason and suggest user-secrets.
![[WhatsApp Image 2026-12-13 at 12.03.05.jpeg]]
### Connects to next
Your guardrails are done. Next you teach Claude **how to do recurring jobs your way**. That's skills.

---

## Phase 6: Skills (repeatable procedures, loaded on demand)

### Goal
Package a procedure ("how we add an endpoint") so Claude follows it the same way every time.

### The logic
- **Progressive disclosure:** at startup only each skill's `name` and `description` enter the context. The full `SKILL.md` loads only when the skill is used, so you can have many skills cheaply.
- Claude picks a skill by reading its **description**. Write the description for *when* to use it, not just what it is.
- `disable-model-invocation: true` means only **you** can start the skill with `/name`. Use it for anything with side effects.
- `` !`command` `` runs **before** Claude sees the skill, and its output is pasted in. That gives Claude fresh facts without spending a tool call.
- Skills replace the older `.claude/commands/*.md` files, which still work. Use skills for new work, because only skills can hold extra files such as templates.

### Practical
`.claude/skills/new-endpoint/SKILL.md`, which Claude may use by itself:
```markdown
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
```
`.claude/skills/pre-commit-check/SKILL.md`, which only you can start:
```markdown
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
```

### Check
Run `/skills` to see both skills. Type `/pre-commit-check`. Then, in a new session, ask *"add a GET /tasks/{id} endpoint"* and see whether Claude picks `new-endpoint` by itself.

### Connects to next
`pre-commit-check` calls a **subagent**. Next you build it.

---

## Phase 7: Subagents (specialists with their own context)

### Goal
Create a code reviewer that looks at changes with fresh eyes.

### The logic
- A subagent runs in its **own context window**. It does its work (reading many files, for example), and only its **final summary** returns to the main conversation. This keeps the main context clean.
- Fresh context also means a fairer review. The reviewer didn't write the code, so it isn't "anchored" on the main agent's reasoning.
- You can **limit its tools**. A reviewer that can only read can't accidentally change anything.
- Claude chooses a subagent by its `description`, the same way as skills.

### Practical
`.claude/agents/code-reviewer.md`:
```markdown
---
name: code-reviewer
description: Reviews changed C# code for bugs, security issues and project-convention violations. Use after implementing a feature and before a commit.
tools: Read, Grep, Glob
model: sonnet
---
You are a strict reviewer for TaskTracker.
Check the files you are given against .claude/rules/ and AGENTS.md.
Report only real problems, each with file:line, why it is wrong, and a fix.
If you find nothing important, say so. Do not invent issues.
```

### Check
Ask *"use the code-reviewer subagent on src/"*. Watch it run, then notice that only a summary returns to your conversation.

### Connects to next
So far Claude can only use built-in tools. Next, you connect **outside** tools.

---

## Phase 8: MCP (connecting external tools)

### Goal
Understand how Claude gets extra tools (docs search, databases, issue trackers) through MCP servers.

### The logic
- MCP (Model Context Protocol) is a standard way to plug a tool server into Claude. Each server's tools become tool definitions in the context (see Phase 0).
- Scopes: `local` (default, just you), `project` (a committed `.mcp.json`, shared with the team), `user` (all your projects).
- Every MCP tool adds definitions to the context and is outside code you control. Add only the servers you really use.
- Secrets for MCP servers go in environment variables, **never** in `.mcp.json`.

### Practical
A .NET-friendly example is a documentation server, so Claude can check current Microsoft docs instead of guessing:
```bash
claude mcp add --transport http --scope project microsoft-learn https://learn.microsoft.com/api/mcp
```
> [!question] Not verified
> I didn't verify that this Microsoft Learn MCP URL is current. Check Microsoft's docs before adding it. The command format (`--transport http --scope project`) is from the Claude Code docs.

### Check
Run `/mcp` and confirm the server connects. Ask a question about a recent ASP.NET feature and see whether Claude uses the tool.

### Connects to next
You now have all the building blocks. Phase 9 is about **using** them well in a session.

---

## Phase 9: Memory and context management (how to work day to day)

### Goal
Keep Claude sharp during long work.

### The logic
- **Auto memory:** Claude writes its own notes to `~/.claude/projects/<project>/memory/`. Up to 200 lines of the `MEMORY.md` index load each session. These notes are machine-local and not in git. Your `CLAUDE.md` is the shared, human-written memory.
- **Context fills up.** The fuller it is, the more easily early instructions get lost. Your tools for this:
  - `/clear` between unrelated tasks (a fresh start)
  - `/compact <focus>` to summarize the conversation and keep what matters
  - `/rewind` (or Esc twice) to undo to an earlier point
  - `/context` to see what is using space

### A working loop that uses every phase
```text
1. Plan        -> plan mode: Claude reads and proposes, edits nothing (Phase 0 loop + rules)
2. Implement   -> skill /new-endpoint (Phase 6), rules auto-load (Phase 3)
3. Guard       -> permissions + hooks block bad actions (Phases 4-5)
4. Verify      -> dotnet test, as CLAUDE.md requires (Phase 1)
5. Review      -> code-reviewer subagent (Phase 7)
6. Check       -> /pre-commit-check, then YOU commit
7. Reset       -> /clear before the next task
```

### Check
Do steps 1-7 once on a tiny change. Use `/context` before and after a `/compact`.

---

## Phase 10: Capstone (your decision when to start)

### Goal
Use the whole architecture to build TaskTracker's first feature for real.

> [!warning] This phase writes real C# code
> Your learning repo's CLAUDE.md says "learning only, no code". The `claudeMdExcludes` from Phase 4 stops that rule loading inside TaskTracker, but **you** decide when you're ready. Until then, Phases 0-9 are complete on their own.

### Practical
1. Ask Claude to create the solution (`src/TaskTracker.Api`, `tests/TaskTracker.Tests`) in plan mode first.
2. Add `GET /tasks`, `GET /tasks/{id}` and `POST /tasks` using `/new-endpoint`.
3. Run the Phase 9 loop for each endpoint.
4. Afterwards, write down which component helped most and which one Claude ignored. That is real material for your article.

### Optional later: plugins
When the setup works well, you can bundle the skills, agents, hooks and MCP config into a **plugin** (`.claude-plugin/plugin.json`) and reuse it in other projects. Learn this only after Phases 0-10.

---

## Quick reference: what each piece is for
| Component | Purpose | Loaded when | Advice or enforced |
|---|---|---|---|
| CLAUDE.md | Short project instructions | Every session | Advice |
| AGENTS.md | Tool-neutral project facts | Through `@AGENTS.md` import | Advice |
| CLAUDE.local.md | Personal project notes | Every session | Advice |
| rules/ (no paths) | Always-true topic rules | Every session | Advice |
| rules/ (with paths) | File-specific rules | When matching files are touched | Advice |
| Skills | Repeatable procedures | Name and description always, body on use | Advice |
| Subagents | Isolated specialist work | When called | Advice, but tools can be limited |
| Permissions | Allow / ask / deny tools | Every tool call | **Enforced** |
| Hooks (command) | Custom checks and automation | At lifecycle events | **Enforced** |
| MCP | External tools | Tool definitions in context | Tools are gated by permissions |
| Auto memory | Claude's own learned notes | Index each session | Advice |

## Verification notes
- Checked against the official docs on 2026-12-08: memory, skills, sub-agents, hooks, settings, permissions, MCP, best-practices and commands pages at https://code.claude.com/docs.
- Not verified:
  - which shell runs hooks on Windows;
  - the Microsoft Learn MCP URL;
  - the full plugin file list.
- Claude Code changes often. If a command behaves differently, the docs win over this note.

## Questions

<!-- Write your questions below. Claude will answer under each one. -->
