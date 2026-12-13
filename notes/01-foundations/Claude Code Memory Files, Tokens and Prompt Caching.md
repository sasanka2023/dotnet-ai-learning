---
title: Claude Code Memory Files, Tokens and Prompt Caching
topic: foundations / context window / prompt caching
source: Claude Code session (Q&A about the /memory token list)
created: 2026-12-12
status: draft
last-reviewed:
tags: [claude-code, tokens, context, prompt-caching]
---

# Claude Code Memory Files, Tokens and Prompt Caching

## Summary
Claude Code loads memory files (CLAUDE.md, AGENTS.md, rules) into the context at session start. The numbers shown next to them are token counts. These tokens are re-sent with every message, but prompt caching makes that cheap and fast.

## Notes

### 1. What the token numbers in `/memory` mean
Those are the **memory files Claude Code loads into the context at the start of every session**. The number is roughly how many **tokens** each file uses.

| File | Tokens | What it is |
|---|---|---|
| `~\Desktop\AI\dotnet-ai-learning\CLAUDE.md` | 1.1k | Repo-level instructions (the "study supporter" rules) |
| `CLAUDE.md` | 221 | TaskTracker project instructions |
| `AGENTS.md` | 212 | Stack, commands, conventions (imported via `@AGENTS.md`) |
| `.claude\rules\security.md` | 59 | Security rules |

**What a token is:** the chunk of text an LLM actually reads. Roughly ¾ of an English word, or about 4 characters. "1.1k" is about 1,100 tokens, around 800 words.

**Why it matters:**
- These files are included in every conversation, so they use part of the context window before you type anything.
- They also count toward usage and cost, though prompt caching makes the repeated part cheap.
- About 1.6k tokens in total is tiny. Context windows are hundreds of thousands of tokens.
- Practical rule: keep CLAUDE.md files short and specific. A bloated one wastes context and can dilute the instructions that matter.

### 2. Loaded once per session, but sent with every message
**Loaded once per session.** At session start, Claude Code reads the files and puts them at the top of the conversation. They stay there. It doesn't re-read them from disk after each chat message.

**Sent again with every message.** The model has no memory between calls. Each time you send a message, the whole conversation so far is sent to the API again: memory files, system prompt, and all earlier messages. So the 1.6k tokens travel with every turn.

Two things keep this cheap:
1. **Prompt caching** (see below). The start of the conversation is identical each turn, so it gets cached.
2. **They're small.** Tool outputs, files read, and chat history grow during a session and are the real cost.

**Exceptions:**
- If you edit a CLAUDE.md mid-session, the change may not show up until a new session or a reload.
- When the conversation gets very long, it's summarized (compacted). The memory files are reloaded fresh after that.
- Subdirectory CLAUDE.md files (like the TaskTracker one) can load later, when work starts in that folder.

### 3. How prompt caching works
Prompt caching lets the API skip re-processing the beginning of a prompt that it has already seen.

**Core idea.** Before the model generates anything, it has to process every input token. That's the expensive part. If the first 50k tokens are identical to the last request, the API reuses the saved internal state instead of recomputing it.

**It's prefix-based.** The cache matches the **exact beginning** of the prompt, token for token, up to a marker.

```
[tools] → [system prompt] → [CLAUDE.md memory] → [message 1] → [reply 1] → [message 2] ...
|______________ cached prefix ______________|     |__ new, processed normally __|
```

- If the first N tokens are identical, those N are a cache hit.
- If anything changes in the middle, everything from that point on is a miss.
- So stable stuff (tools, system prompt, memory files) goes first, and changing stuff goes last.

**How you use it (API level).** Mark a cache breakpoint with `cache_control` on a content block. The API caches everything up to and including that block. Claude Code does this automatically.

```json
{
  "type": "text",
  "text": "...long, stable instructions or document...",
  "cache_control": { "type": "ephemeral" }
}
```

**Cost (roughly, from memory, not re-verified against current docs):**

| Operation | Price vs normal input |
|---|---|
| Cache **write** (first time) | about 1.25x (5 min TTL) |
| Cache **read** (hit) | about 0.1x |

The first request costs slightly more. Each later hit is around 90% cheaper and faster.

**Rules to know:**
- **Expiry (TTL):** default about 5 minutes, refreshed on each hit. A 1-hour option exists at a higher write price. If you go idle past the TTL, the next message pays the write cost again.
- **Minimum size:** the prefix must be at least around 1,024 tokens (more for some models). Tiny prompts aren't cached.
- **Exact match required:** one changed character, a reordered tool, or a timestamp in the system prompt breaks the cache from that point.

### 4. Why this matters when building with .NET
In a RAG app or agent, put the big stable parts (system prompt, tool definitions, reference documents) **first**, and the user's question **last**. Never put something like `DateTime.Now` at the top of the system prompt: it changes every request and kills the cache.

Caching is an optimization of cost and speed only. The model's output is the same with or without it.

## Questions
- What are the exact current prices, TTL options and minimum token sizes per model? (check the official Anthropic docs)
- How do I see cache hit/miss numbers in the API response (usage fields)?
