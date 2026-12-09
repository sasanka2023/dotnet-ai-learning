---
title: Writing About Claude - Study Supporter and Corrections
topic: Article ideas
source: Written by Claude, based on this repo
created: 2026-12-07
status: draft
last-reviewed:
tags: [article, claude, writing]
---

# Writing About Claude: Study Supporter and Corrections

## Summary
Two connected article ideas, both built from what you already did in this repo:
1. Using Claude as a **study supporter**, not an answer machine.
2. What Claude **corrected in your notes**, and what it could not check.

Neither needs ML knowledge. The value is your real examples.

> [!warning] Claude correction
> Earlier I called idea 2 "What Claude got wrong in my notes". That title is misleading. The real material is what Claude **corrected in your notes**. Claude can also be wrong, and that is covered at the end of Part 2.

## Part 1: Claude as a study supporter, not an answer machine

### The core idea
By default, Claude tries to do the work for you. You can change its **role** by writing rules in `CLAUDE.md`. Most posts explain what `CLAUDE.md` is. Yours would show what a *good set of rules* looks like for a real goal.

### What is different about your setup (all real, from your repo)
| Rule in CLAUDE.md | Why it matters |
|---|---|
| No tasks, homework or quizzes unless you ask | You stay in control of what and when you study |
| Never delete, rewrite or reorder your text | Your notes stay yours |
| Claude adds only marked callouts (`info`, `warning`, `question`, `example`) | You can always see what is yours and what is Claude's |
| "Learning only, no code" phase | You learn concepts before building |
| Be honest, say when unsure, check fast-changing facts | You can trust the corrections more |
| `CONTEXT.md` read every session | Claude does not carry the conversation from one session to the next, so a file does it |
| Slash commands (`/verify-note`, `/enrich-note`...) | Repeated jobs become one short command |

### Small example of the callout idea
```markdown
- dimensions are tone, formality ...          <- your line, untouched

> [!warning] Claude correction
> Dimensions are not named traits. ...         <- Claude's part, clearly marked
```

### Suggested article outline
1. **Hook:** "I wanted AI to help me learn, not to learn for me."
2. **Problem:** the default behavior (Claude rewrites everything, gives homework, lectures).
3. **Setup:** 3 rules only (do not touch my text, callouts only, no tasks unless I ask). Do not list all 7.
4. **Proof:** one before/after of a note (see Part 2).
5. **Limits:** it needs your discipline, and you must still check facts.
6. **Takeaway:** the rules matter more than the tool.

## Part 2: What Claude corrected in your notes

### The core idea
Show real mistakes from a real note, why each was wrong, and what the right version is. Beginners make exactly these mistakes, so readers learn the concept and see the method at the same time.

### Real examples from your Vector Database note
1. **"Dimensions are tone, formality, ..."**
   - Wrong idea: each dimension has a human name.
   - Right version: no single dimension means one thing. Meaning is spread across all the numbers.
2. **"Different dimensional vectors" in one database**
   - Wrong idea: vectors can have different sizes.
   - Right version: the embedding model fixes the size (e.g. 384), and one collection uses one size.
3. **Score thresholds 0.7 / 0.5 / 0.3**
   - Not exactly wrong, but easy to misread as universal.
   - Right version: they are examples. They depend on the model and your data, and a score is not a probability.
4. **Empty `chunk overlap -` line**
   - Not an error, a gap. Claude filled it with the "not" example.

### What makes a good correction (this is your article's real lesson)
- It says what is wrong **and** what is right.
- It sits right next to the wrong line.
- It does not erase your original text.
- It admits uncertainty. In your note Claude did **not** guess which of ChromaDB or Pinecone the video called "scalable". It asked you. It also said it had **not verified** model dimension sizes against current docs.

### Suggested article outline
1. **Hook:** one misconception, such as "I thought each dimension was a trait like tone."
2. **Show:** your original line, then the correction callout.
3. **Explain:** the right idea in 3 sentences.
4. **Repeat** for 2 or 3 examples. No more.
5. **Honest part:** what Claude could not verify, and that you still check important facts yourself.
6. **Takeaway:** use Claude to find gaps in your understanding, not to replace it.

### Practical tips before you publish
- Use your own words and your own examples. Your images come from someone else's video, so do not reuse them in a public article. Redraw them, or describe them.
- Do not include API keys, company names or private data.
- Keep it short. One idea per article is enough.
- You can write Part 1 and Part 2 as two separate posts. Part 2 is the easier one to start with.

## Questions

<!-- Write your questions below. Claude will answer under each one. -->
