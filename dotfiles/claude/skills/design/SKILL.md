---
name: design
description: Interview the user about a feature, change, plan or decision until nothing about it is left to guess, recording what is agreed in the project's `docs/decisions/`. Only invoke when the user explicitly runs /design.
disable-model-invocation: true
argument-hint: "[feature, change, plan or decision]"
allowed-tools: Read, Grep, Glob
---

Interview the user until every open decision about the subject is settled,
recording what is agreed as you go. Do not carry it out. The subject does not have to be
code.

## 1. Prepare

Read what the subject depends on before asking anything: the code a change would affect,
what a new system will connect to, or the documents and facts behind a plan. Include
related files in the project's `docs/decisions/`. Treat what they record as settled, and
say so if the subject would change it.

Open with a sentence or two on the goal as you understand it, so that a misunderstanding
surfaces early. Say so if something simpler, or doing nothing, would meet that goal. If
the subject is too big to settle in one session, propose how to split it and which part
to take first.

## 2. Interview in rounds

In each round, ask every question that can be answered now, then wait. Hold back any
question that depends on an answer still open. Build the next round from the answers,
including what they open up: "we'll use a cache" raises invalidation.

- Look up facts yourself, before the round that needs them. Ask only for decisions, and
  for facts that only the user has, such as a budget or a deadline.
- Ask one thing per question, and number them in one sequence across all rounds.
- With each decision, give your recommended answer and the reason, worded so that "yes"
  accepts it. If the choice is close, say what your recommendation gives up, so that the
  user decides rather than nods along. Ask for a fact plainly, without guessing it.
- Tie each question to a concrete case: "What happens when a widget is deleted while
  another process holds a reference to it?", not "Have you thought about deletion?"
- If one option is clearly best and easy to change later, do not ask. List it at the end
  of the round as an assumption, which stands unless the user objects.
- If an answer conflicts with an earlier one or with the facts, say so and reopen what it
  affects.
- If the user does not know, or the answer depends on seeing or measuring something,
  propose the smallest experiment or prototype that would settle it. Continue with
  whatever does not depend on it.

Cover how things could fail, how to tell that the result worked, and what is out of
scope, not only what should happen.

Keep going until no decision is open. Do not stop because the remaining ones seem minor.
If the user ends the interview early, list what is still open, with your recommendations.

## 3. Settle the interface

When the subject adds or alters something that other code or users depend on, such as
functions, types, CLI flags or an API, settle its shape in the rounds too:

- Sketch the call sites first. Where callers exist, show how a real one would look.
- Then show the signatures, types and errors, with no implementation.
- If the shape is not obvious, offer two that differ in structure, not just naming. Say
  what each makes easy and hard, and recommend one.
- Check the choice against the hardest edge case discussed so far.

## 4. Record as you go

After each round of answers, before asking the next, write what was settled to
`docs/decisions/YYYY-MM-DD-<topic>.md` at the project's root, without asking. Create the
directory if needed. If the subject is not about the current project, use the session's
scratchpad or temporary directory instead, so that personal matters do not end up in a
repository.

Mark the file as a draft at the top, and give its full path when you create it. After
that, edit only what changed. When an answer changes an earlier decision, rewrite that
decision instead of adding the new one below it. Do not copy decisions into `AGENTS.md` or
`CLAUDE.md`.

Write for someone who has not seen the conversation. Keep exact values, limits and
exclusions as the user gave them. Leave out sections with nothing to say:

- **Goal:** what this accomplishes, and how to tell that it worked
- **Decisions:** what was chosen, with the reason where it is not obvious, and any real
  alternative that was turned down
- **Assumptions:** what you chose and the user did not object to
- **Interface:** the agreed signatures, types and errors, with one example call. State
  that if implementation shows the interface is wrong, the implementer should stop and
  raise it, not change it or work around it
- **Edge cases and risks:** what could go wrong, and how it is handled or noticed
- **Out of scope:** what was excluded
- **Open items:** what is undecided or deferred, and what would settle each one

## 5. Confirm

When the interview ends, fix anything missing or out of date in the file, then show its
contents in chat and ask the user to confirm them. After corrections, show only what
changed. Once the user confirms and any review is finished, mark the file as agreed and
give its full path. If it replaces a decision in an older file, mark that decision there
as superseded and link to the new file.

## 6. Offer a fresh review

When asking for that confirmation, also offer a fresh review if the result would be hard
to reverse or crosses a module, service or team boundary. Run it only if the user accepts.

Give a subagent the requirements, the decisions and interface without the reasoning
behind them, and the paths or links of the relevant material. Put the decisions in its
prompt and tell it not to open the decision file, which holds the reasoning. Ask it only
for ways the result could fail to meet the requirements, or to say that it found none.

The reviewer has not seen the conversation, so check each finding against the sources and
what was agreed. Report the ones that hold up, and update the file with what the user
decides.
