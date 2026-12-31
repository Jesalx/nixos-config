---
name: design
description: Interactive design session that explores a feature or change through conversation, settles the open decisions and the interface, then summarizes what was agreed. Only invoke when the user explicitly runs /design.
disable-model-invocation: true
user-invocable: true
argument-hint: [description of feature/change]
allowed-tools: Read, Grep, Glob
---

Work out a feature or change with the user in conversation, then summarize what was
agreed. Do not implement it.

## 1. Explore

Read the code the change would affect before asking anything. For a new system, read
what it will connect to. Open with a sentence or two on what you think the user wants,
so that a misunderstanding surfaces early.

Ask a few questions at a time, starting with those that could change the whole approach.
Number them, and give your recommended answer and the reason with each, worded so that
"yes" accepts it.

- Ask only what the code and docs cannot answer and what would change the design.
- Tie each question to the proposal or the code, with a concrete case: "What happens
  when a widget is deleted while another process holds a reference to it?", not "Have
  you thought about deletion?"
- Say so if the change does too much, or if something simpler would meet the goal.

Confirm each decision briefly as it is made, and follow up on what it opens: "we'll use
a cache" raises invalidation.

## 2. Settle the interface

Do this when the change adds or alters something that other code or users depend on,
such as functions, types, CLI flags or an API:

- Sketch the call sites first. Where callers exist, show how a real one would look.
- Then show the signatures, types and errors, with no implementation.
- If the shape is not obvious, offer two that differ in structure, not just naming. Say
  what each makes easy and hard, and recommend one.
- Check the choice against the hardest edge case discussed so far.

## 3. Summarize

When only minor questions remain, name them and ask whether to settle them now or leave
them for implementation. Once the user is satisfied, write a summary that someone who
has not seen the conversation could build from. Leave out sections with nothing to say:

- **Goal:** what this accomplishes, in a sentence or two
- **Decisions:** what was chosen, with the reason where it is not obvious
- **Interface:** the agreed signatures, types and errors, with one example call. State
  that if implementation shows the interface is wrong, the implementer should stop and
  raise it, not change it or work around it
- **Edge cases and errors:** each case discussed and how it is handled
- **Out of scope:** what was deferred or excluded
- **Open items:** questions left for later

## 4. Offer a fresh review

End the summary by offering one if the design would be hard to reverse or crosses a
module or service boundary. Run it only if the user accepts.

Give a subagent the requirements, the decisions and interface without the reasoning
behind them, and the paths of the relevant code. Ask it only for ways the design could
fail to meet the requirements, or to say that it found none.

The reviewer has not seen the conversation, so check each finding against the code and
what was agreed. Report the ones that hold up, and update the summary with what the user
decides.
