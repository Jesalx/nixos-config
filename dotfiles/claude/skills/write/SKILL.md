---
name: write
description: Process for writing or revising a document longer than a few paragraphs, such as a report, design doc, research write-up, README, explainer or proposal. Use when asked to write, draft, rewrite, tighten or edit such a document, or when a task's deliverable is one. Shorter prose (chat replies, commit messages, PR descriptions, code comments) needs only the writing rule, not this skill.
argument-hint: [what to write, or a path to revise]
---

The writing rule governs the words throughout. This skill adds the process
for a document: decide what it must say, draft it in an order that serves the
reader, then revise and test it.

## Task

$ARGUMENTS

If this is empty, the task is the document the conversation calls for.

## 1. Brief

Settle four things before drafting. Infer what you can from the request and
context; ask only for what is missing and would change the document.

- **Reader**: who they are and what they already know.
- **Purpose**: what the reader should know, believe or do afterward.
- **Form**: the kind of document and any required template.
- **Evidence**: the sources, data or code the claims rest on.

When revising, the existing text supplies most of this, and its facts are
fixed.

## 2. Compress

Identify the document's key claims, one to three of them, and state each in a
single sentence. If you cannot, the thinking is unfinished; resolve that before
writing prose. Everything in the document exists to support these claims.
Material that does not goes to an appendix or out.

## 3. Draft

- Open with the key claims, the scope and who the document is for. A reader
  who stops after the first paragraph should leave with the point.
- Order sections by what the reader needs, not by the order the work happened.
- Use headings that say what a section establishes, when the document is long
  enough to need them.
- Prefer prose. Use a list only for items that are truly parallel or ordered,
  and a table only for data with real rows and columns.
- Cite the source of every factual claim: `file:line`, a link or a reference.
- State limitations where they apply, not in a disclaimer at the end.

A paragraph in the target register:

> Most requests never reach the database: the cache answers 94% of them. The
> eviction policy matters more than cache size. Doubling memory raised the hit
> rate by 2 points, while switching from LRU to LFU raised it by 11.

Not:

> It is worth noting that the caching layer plays a crucial role in the overall
> performance of the system. There are several factors that contribute to this,
> including memory usage, eviction strategy, and network latency.

## 4. Revise

Revise from the largest unit to the smallest. Fixing sentences in a section
that will be cut is wasted work.

1. **Structure**: does the opening state the point, and does each section serve
   a key claim?
2. **Paragraphs**: read only the first sentences, in order. They should outline
   the argument.
3. **Sentences**: apply the writing rule's sentence rules.
4. **Cuts**: apply the delete test to every sentence. Expect to cut a fifth of a
   first draft.
5. **Tells**: sweep for the writing rule's tells.
6. **Facts**: compare against the brief and the sources. Every number, quote,
   name and claim must survive unchanged.

## 5. Reader test

For documents over about 500 words, or when the user asks, test the draft on a
reader without your context. Write three to five questions the intended reader
would need answered. Give a fresh subagent only the document and those
questions, and ask it to answer each, then to name anything ambiguous and any
knowledge the document assumes. Each wrong or uncertain answer marks a passage
to revise. Repeat until the answers are correct and the subagent reports no
new gaps.

## Output

Deliver the document, not commentary about it. When revising, note substantive
changes (cut sections, corrected claims, open questions) in a few lines after
it. Do not explain style edits unless asked.
