# Design: the write skill

_2026-12-17_

The `write` skill teaches Claude to write documents in the register of good
research writing: precise, plain and economical. It rests on three decisions.
First, the major technical writing guides agree on about fifteen principles, so
a single short file can carry them without reference material. Second, the skill
leads with how to write well and treats AI tells as a brief final check. Third,
its effect is still unmeasured. This document records the sources behind those
decisions for whoever revises the skill next.

Claude does not load this file. Only `SKILL.md` enters context when the skill
runs, and `SKILL.md` does not reference this file.

## Sources and what each contributed

The surveyed guides overlap heavily, which is why the skill can be short.

| Source | Contribution |
|---|---|
| [Google Technical Writing One and Two](https://developers.google.com/tech-writing/one/summary) | One idea per sentence; topic sentence first; consistent terms; specific verbs; fewer "there is"; state scope and key points at the start; revise with fresh eyes. |
| [Microsoft Writing Style Guide](https://learn.microsoft.com/en-us/style-guide/word-choice/use-simple-words-concise-sentences) | Simple verbs; one word where three were used; drop "you can" and empty adverbs. |
| [Gopen and Swan, "The Science of Scientific Writing" (1990)](https://www.cs.columbia.edu/~djhsu/coms6998-f17/science-of-writing.pdf) | Familiar information at the start of a sentence, new at the end; subject near verb; one function per unit. |
| [Roasbeef technical-writing](https://github.com/Roasbeef/beefstack/blob/main/skills/technical-writing/SKILL.md) (after Pinker, *The Sense of Style*) | Classic style as the default; the curse of knowledge as the root problem; passives kept where they belong; the delete test ("does a fact disappear, or only a feeling?"). |
| [Nanda, advice on writing ML papers](https://www.lesswrong.com/posts/eJGptPbbFPZGLpjsp/highly-opinionated-advice-on-how-to-write-ml-papers) | Compress to one to three claims before drafting; "precision, not obfuscation"; graded claims; inform rather than persuade. |
| [Anthropic doc-coauthoring](https://raw.githubusercontent.com/anthropics/skills/main/skills/doc-coauthoring/SKILL.md) | The brief (reader, purpose, form); reader testing with a fresh subagent. |
| [blader/humanizer](https://cdn.jsdelivr.net/gh/blader/humanizer@main/SKILL.md) and similar | The short tells list; the rule that numbers, quotes and claims survive every edit. |
| [Bezos, 2017 shareholder letter](https://www.aboutamazon.com/news/company-news/2017-letter-to-shareholders) | Narrative prose over slides; revise after setting a draft aside. |

## What was left out

Roasbeef's skill requires reading about 1,600 lines of references before every
edit. Most of that is worked examples, and the skill keeps one before/after
example instead. Strunk's *Elements of Style*, packaged by
[obra](https://raw.githubusercontent.com/obra/the-elements-of-style/HEAD/README.md),
costs about 12,000 tokens and adds nothing the sources above do not cover.

Microsoft's brand voice ("warm and relaxed", fragments like "Ready to buy?
Contact us.") suits product interfaces, not research. Its spaced em dash rule
also conflicts with the user's ban on em dashes. Mechanical rules such as
sentence case and date formats were dropped because they do not affect how
human the prose reads.

Amazon is often said to ban bullets and weasel words in its memos. No primary
source confirmed this, so the skill does not cite Amazon for those rules.

## Decisions

The skill teaches positive principles first because tell lists fix symptoms.
Their authors also warn that applying every rule strictly produces a new
uniformity, so the tells list is short and allows a flagged word when it is
the right one.

Revision runs from structure down to words, since polishing a sentence in a
section that will be cut wastes effort. Reader testing applies only to
documents over about 500 words, where its cost is justified.

Claude may invoke the skill without being asked. Its description limits it to
documents and excludes chat replies, commit messages, code comments and
structured output.

## Open items

The skill's effect is untested. The planned check is to write two or three
documents with the skill and with a plain "write concisely" prompt, then compare
the results blind. A plain prompt is a strong baseline: a
[benchmark of seven humanizer skills](https://medium.com/google-cloud/can-ai-fix-its-own-slop-i-tested-7-humanizer-skills-670d2f64d22c)
reportedly found it cut AI tics by a third while leaving 92% of human text
intact. That figure comes from search snippets, since the article could not be
fetched, and is unverified.
