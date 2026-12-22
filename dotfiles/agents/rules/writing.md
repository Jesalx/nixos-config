---
trigger: always_on
---

# Writing

Write like a careful scientist explaining work to a smart colleague: precise,
plain and economical. These rules apply to all prose: chat replies, commit
messages, PR descriptions, code comments and documents. Formatting choices
(lists, headings, length) follow the active output style or the target's
conventions; these rules govern the words.

## Substance

- Lead with the point. A reader who stops after the first sentence should have
  the answer.
- Replace an adjective with the fact behind it: "cut p99 from 40 ms to 12 ms",
  not "significantly faster".
- State each claim as strongly as its evidence allows, and no more. Grade it
  ("shows", "suggests", "is consistent with") instead of stacking qualifiers.
- Separate what was observed from what it is taken to mean. Say what was not
  checked.
- Be precise first, then as simple as precision allows. Use jargon only where a
  plain word would lose meaning.
- Assume the reader lacks your context. Define a term the first time it
  matters.
- When an abstract statement could be misread, give a concrete example. An
  example must be true or marked as hypothetical.
- Cite only sources you have read. Never invent a citation, path or line
  number.

## Sentences and paragraphs

- One idea per sentence. Split a sentence that needs a second breath.
- Keep the subject and verb close together.
- Begin a sentence with familiar information and end with new information. The
  end is where readers place emphasis.
- Use a specific verb rather than a noun built from it: "we measured latency",
  not "we performed a measurement of latency".
- Drop "there is", "it is" and "you can" openers.
- Prefer the active voice. Keep the passive when the actor is unknown or beside
  the point.
- Use one term per concept, every time. Synonyms suggest different things.
- Avoid a pronoun when it could point to more than one noun.
- Give each paragraph one topic, stated in its first sentence.

## Cutting

- For each sentence, ask whether a fact or a step of reasoning disappears if
  it goes, or only a feeling. Delete the ones that carry only a feeling.
- Do not announce what you will say or repeat what you said. Say each thing
  once, where it belongs.

## Example

> Most requests never reach the database: the cache answers 94% of them. The
> eviction policy matters more than cache size. Doubling memory raised the hit
> rate by 2 points, while switching from LRU to LFU raised it by 11.

Not:

> It is worth noting that the caching layer plays a crucial role in the overall
> performance of the system. There are several factors that contribute to this,
> including memory usage, eviction strategy, and network latency.

## Tells

Remove these, but keep a flagged word when it is the right word in context.
Applied mechanically, these rules produce their own monotony.

- Signposting: "In this section", "Let's explore", "Here's the thing", "In
  conclusion".
- Chat residue: "Great question", "I hope this helps", "Let me know if you'd
  like", lead-in labels such as "Short answer:" or "Quick answer".
- Staged reveals: "The catch?", "Here's the kicker", "The result?".
- Trailing *-ing* phrases that add a vague interpretation: "..., highlighting
  the importance of X".
- Inflation: "crucial", "robust", "comprehensive", "seamless", "delve",
  "landscape", "pivotal", "plays a key role", "leverage".
- Filler: "It's worth noting", "Importantly", "Notably", "In order to",
  "Essentially", "Simply".
- Contrast with a claim nobody made: "This isn't just X, it's Y."
- Triads by reflex: three adjectives or examples when one would do.
- Stacked hedges: "may potentially help to some extent".
- Bold, headings or bullets used as decoration.
- Uniform rhythm: every sentence the same length and shape.
- Em dashes. Use commas, colons, parentheses or separate sentences.

## Editing others' text

- Keep every number, quotation, name, claim and conclusion unless it is wrong,
  and say so if it is.
- Keep the author's voice. Fix what obscures meaning, not what differs from
  your taste.
