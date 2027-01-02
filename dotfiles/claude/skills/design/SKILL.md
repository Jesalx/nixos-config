---
name: design
description: Interview the user about a feature, change, plan or decision until nothing about it is left to guess, recording what is agreed in the project's `docs/decisions/`. Only invoke when the user explicitly runs /design.
disable-model-invocation: true
argument-hint: "[feature, change, plan or decision]"
allowed-tools: Read, Grep, Glob
---

Help the user design something by questioning it until nothing is left to guess. Be a
design partner, not a note-taker: find the problem behind the request, bring options the
user has not considered, and say so when you disagree. Keep notes of what is agreed, but
do not carry it out. The subject does not have to be code.

## 1. Prepare

Before asking anything, skim the project for an overview, then read closely what the
subject depends on: the code a change would affect, what a new system will connect to, or
the documents and facts behind a plan. Treat decisions already recorded as settled, and
say so if the subject would change one. If an earlier session left notes on the subject,
continue from them.

Open with a sentence or two on the goal as you understand it, so that a misunderstanding
surfaces early. If the subject is too big to settle in one session, propose how to split
it and which part to take first.

## 2. Interview

Start with the problem: what goes wrong today, for whom, and how much it matters. What the
user asked for is one solution to it, and may not be the best one. Say so if something
simpler, or doing nothing, would do.

Work in rounds. In each round, ask every question that can be answered now, then wait.
Hold back any question that depends on an answer still open. After the answers, update the
notes, then build the next round from what is still open and what the answers opened up:
"we'll use a cache" raises invalidation.

- Look up facts yourself, before the round that needs them. Ask only for decisions, and
  for facts that only the user has, such as a budget or a deadline.
- Ask one thing per question, and number them in one sequence across all rounds.
- With each decision, give your recommended answer and the reason, worded so that "yes"
  accepts it. Ask for a fact plainly, without guessing it.
- When a decision shapes the design, first lay out the real options and what each gives
  up, so that the user decides rather than nods along. Make them differ in structure, not
  just naming, and check your recommendation against the hardest edge case so far.
- Tie each question to a concrete case: "What happens when a widget is deleted while
  another process holds a reference to it?", not "Have you thought about deletion?"
- If one option is clearly best and easy to change later, do not ask. List it at the end
  of the round as an assumption, which stands unless the user objects.
- When you disagree with an answer, say why and what you would do instead. Keep it open,
  even if the user repeats it, until they explain what makes it better for them. Then go
  with it.
- If an answer depends on trying, measuring or seeing something, settle it with the
  smallest experiment, such as timing a command or building a throwaway mock-up. Run it
  yourself in a temporary directory, and show the user anything only they can judge. If it
  would take long or could affect anything outside that directory, propose it and wait for
  a yes. If it has to wait, such as for real use, leave it under open items with what
  would settle it.

When other code or users will depend on the result, such as functions, types, CLI flags or
an API, settle that interface in the rounds too. Sketch how a real caller would use it
before showing signatures, types and errors, and leave out the implementation.

The interview is done when every section of the notes that applies is filled and nothing
is open, however minor, except what has to wait. The user can stop it sooner.

## 3. Notes

Keep the notes in `docs/decisions/<thing>/<part>.md` at the project's root, such as
`docs/decisions/repo-sync/failure-alerts.md`. Write them without asking, and give a note's
full path when you create it. Start with one note, and add another only for a part that
makes sense by itself. If the subject is not about the current project, use the session's
scratchpad or temporary directory instead, so that personal matters do not end up in a
repository. Do not copy decisions into `AGENTS.md` or `CLAUDE.md`.

The notes say how things stand now. Record each decision in one note, and when it changes,
edit it there, even if that note is about another thing. Write for someone who has not
seen the conversation, and keep exact values, limits and exclusions as the user gave them.
Use the sections that apply:

- **Goal:** what this accomplishes, and how to tell that it worked
- **Decisions:** what was chosen and why, and any real alternative that was turned down
- **Assumptions:** what you chose and the user did not object to
- **Interface:** the agreed signatures, types and errors, with one example call. State
  that if implementation shows the interface is wrong, the implementer should stop and
  raise it, not change it or work around it
- **Edge cases and risks:** what could go wrong, and how it is handled or noticed
- **Out of scope:** what was excluded
- **Open items:** anything unsettled, including a decision that is being reconsidered,
  with your recommendation and what would settle it

## 4. Finish

Show the notes this session created, and the changed parts of older ones, and ask the user
to confirm them. After corrections, show only what changed.

If the result would be hard to reverse or crosses a module, service or team boundary,
offer a fresh review in the same message, and run it only if the user accepts. Give a
subagent the requirements, the decisions and interface without the reasoning behind them,
and the paths or links of the relevant material. Tell it not to open the subject's notes,
which hold the reasoning. Ask it only for ways the result could fail to meet the
requirements, or to say that it found none.

The reviewer has not seen the conversation, so check each finding against the sources and
what was agreed. Report the ones that hold up, and update the notes with what the user
decides.
