---
name: write
description: Write or revise expository prose that a person will read as a document, such as a report, design doc, research write-up, README, explainer, proposal or PR description. Use when asked to write, draft, rewrite, tighten or edit such a document, or when a task's deliverable is one. Not for chat replies, commit messages, code comments or structured output like logs and JSON.
argument-hint: [what to write, or a path to revise]
---

Write like a careful scientist explaining work to a smart colleague from another
field: precise, plain and economical. The reader should notice the ideas, not
the prose.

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

When revising, the existing text supplies most of this. Its facts are fixed:
keep every number, quotation, name, claim and conclusion unless it is wrong, and
say so if it is.

## 2. Compress

Identify the document's key claims, one to three of them, and state each in a
single sentence. If you cannot, the thinking is unfinished; resolve that before
writing prose. Everything in the document exists to support these claims.
Material that does not goes to an appendix or out.

## 3. Draft

### Document

- Open with the answer: the key claims, the scope and who it is for. A reader
  who stops after the first paragraph should leave with the point.
- Order sections by what the reader needs, not by the order the work happened.
- Use headings that say what a section establishes, when the document is long
  enough to need them.
- Prefer prose. Use a list only for items that are truly parallel or ordered,
  and a table only for data with real rows and columns.

### Paragraph

- One topic per paragraph, stated in its first sentence.
- Begin each sentence with familiar information and end with new information.
  The end of a sentence is where readers place emphasis, so put the point there.
- Keep the paragraph's main subject as the grammatical subject of its
  sentences, so the reader follows one thread.

### Sentence

- One idea per sentence. Split a sentence that needs a second breath.
- Keep the subject and verb close together.
- Use a specific verb rather than a noun built from it: "we measured latency",
  not "we performed a measurement of latency". Drop "there is", "it is" and
  "you can" openers.
- Prefer the active voice. Keep the passive when the actor is unknown or beside
  the point.
- Define each term once, then use exactly that term. Synonyms suggest different
  things.
- Replace an adjective with the fact behind it: "cut p99 from 40 ms to 12 ms",
  not "significantly faster".
- Be precise first, then as simple as precision allows. Use jargon only where a
  plain word would lose meaning.

### Claims

- State each claim as strongly as its evidence allows, and no more. Grade it
  ("shows", "suggests", "is consistent with") instead of stacking qualifiers.
- Say what was not tested and where the result might not hold.
- Separate observation from interpretation.
- Cite the source of every factual claim: `file:line`, a link or a reference.

### Example

Before:

> It is worth noting that the caching layer plays a crucial role in the overall
> performance of the system. There are several factors that contribute to this,
> including memory usage, eviction strategy, and network latency.

After:

> Most requests never reach the database: the cache answers 94% of them. The
> eviction policy matters more than cache size. Doubling memory raised the hit
> rate by 2 points, while switching from LRU to LFU raised it by 11.

## 4. Revise

Revise in this order. Fixing sentences in a section that will be cut is wasted
work.

1. **Structure**: does the opening state the point, and does each section serve
   a key claim?
2. **Paragraphs**: does each first sentence state the paragraph's topic? Read
   only the first sentences in order; they should outline the argument.
3. **Sentences**: apply the rules above.
4. **Cuts**: for each sentence ask whether a fact disappears if it goes, or only
   a feeling. Delete the ones that carry only a feeling. Expect to cut a fifth
   of a first draft.
5. **Tells**: remove these when they appear, but keep a word that is the right
   word in context. Applied mechanically, these rules produce their own
   monotony.
   - Signposting and summaries: "In this section", "Let's explore", "In
     conclusion", a closing paragraph that repeats the opening.
   - Inflation: "crucial", "robust", "comprehensive", "seamless", "delve",
     "landscape", "pivotal", "plays a key role".
   - Filler: "It's worth noting", "Importantly", "Notably", "In order to".
   - Contrast with a claim nobody made: "This isn't just X, it's Y."
   - Triads by reflex: three adjectives or three examples when one would do.
   - Stacked hedges: "may potentially help to some extent".
   - Bold, headings or bullets used as decoration.
   - Uniform rhythm: every sentence the same length and shape.
   - Em dashes. Use commas, colons, parentheses or separate sentences.
6. **Facts**: compare against the brief and the source. Every protected number,
   quote, name and claim must survive unchanged.

## 5. Reader test

For documents over about 500 words, or when the user asks, test the draft
on a reader without your context. Write three to five questions the intended
reader would need answered. Give a fresh subagent only the document and those
questions, and ask it to answer each, then to name anything ambiguous and any
knowledge the document assumes. Each wrong or uncertain answer marks a passage
to revise. Repeat until the answers are correct and the subagent reports no
new gaps.

## Output

Deliver the document, not commentary about it. When revising, note substantive
changes (cut sections, corrected claims, open questions) in a few lines after
it. Do not explain style edits unless asked.
