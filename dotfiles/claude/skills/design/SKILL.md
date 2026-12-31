---
name: design
description: Interactive design session for exploring a feature or change through conversation — surfaces ambiguity, edge cases, trade-offs, and missing requirements, settles the interface, then consolidates agreed decisions into a clear summary. Only invoke when the user explicitly runs /design.
disable-model-invocation: true
user-invocable: true
argument-hint: [description of feature/change]
allowed-tools: Read, Grep, Glob
---

Have a conversation with the user to explore and refine a feature or change
until the design is solid, then consolidate everything into a clear summary.

## Running the session

This is a multi-turn conversation, not a one-shot analysis. It ends when you and
the user agree that the important decisions are made and the key risks are
addressed.

Before asking anything, read the code the change would affect. For a greenfield
feature, read the system it will live in and the interfaces it must satisfy. Open
with a sentence or two on what you think the user wants, so that a
misunderstanding surfaces early.

Ask a few questions at a time, starting with the ones whose answers could change
the fundamental approach. Number them, and give your recommended answer and the
reason with each, worded so that "yes" accepts it. Confirm each decision briefly
as it is made, so that both of you share a record, and follow up on what an
answer opens: "we'll use a cache" raises invalidation.

### What to explore

Use these as a lens, not a checklist. Only raise what's genuinely relevant.

**Design-level:**

- Ambiguity — behaviors the proposal doesn't define, multiple valid
  interpretations
- Missing requirements — scenarios or inputs the proposal is silent on
- Trade-offs — implicit choices where a meaningful alternative exists
- Scope — is this trying to do too much or too little?

**Implementation-level** (when relevant code exists):

- Boundaries — inputs, module interfaces, external systems, concurrency
- Edge cases — zero/empty values, limits, invalid input, timing, state
- Error handling — unchecked errors, partial state on failure, cleanup
- Implicit assumptions — ordering, uniqueness, availability, size
- Security surface — injection, auth gaps, data exposure, resource exhaustion

### How to ask

Be specific and grounded. Questions should reference the actual proposal or
code, not be generic prompts.

Good: "The proposal covers creating and listing widgets, but what should happen
when a widget is deleted while another process holds a reference to it?"
Bad: "Have you thought about deletion?"

Good: "This map is accessed from both the HTTP handler and the background
goroutine — what serializes those accesses?"
Bad: "Is this concurrent-safe?"

If you can illustrate the concern with a short code snippet or concrete
scenario, do it — it helps the user reason about the problem.

### Designing the interface

When the change adds or alters an interface that other code or users depend on
(functions, types, CLI flags, an API), settle it before consolidating:

- Sketch the call sites first, in the conversation. Where callers already exist,
  show how a real one would look after the change.
- Then show the signatures, types and errors, with no implementation.
- If the shape is not obvious, offer two that differ in structure, not just
  naming. Say what each makes easy and hard, and recommend one.
- Check the choice against the hardest edge case discussed so far.

### Converging

As questions get resolved, the conversation naturally shifts from big
architectural questions to smaller details. When you notice this happening — or
when the remaining open items are minor — say so:

"I think the core design is solid. The remaining questions are about [X and Y].
Do you want to settle those now or leave them for implementation?"

The user might want to keep going or might say it's good enough. Either is fine.

## Consolidating

When the user indicates the design is ready (or you both agree), produce a
summary that captures everything discussed. This summary is the main deliverable
— it should be clear enough that someone reading only the summary (not the full
conversation) can understand the design and act on it.

Structure the summary as:

### Design: [feature/change name]

**Goal**: One or two sentences on what this accomplishes.

**Decisions**: The key choices made during the conversation, stated as facts
(not questions). Group related decisions together. Include the reasoning when
it's not obvious.

**Interface** (if one was designed): The agreed signatures, types and errors, with
one example call. State that if implementation shows the interface is wrong, the
implementer should stop and raise it, not change it or work around it.

**Edge cases and error handling**: Specific scenarios discussed and how they'll
be handled.

**Out of scope**: Things explicitly deferred or excluded, so they don't creep
back in.

**Open items** (if any): Questions that were acknowledged but intentionally
left for later.

Adapt this structure to fit the proposal. A small change might not need "out of
scope." A complex feature might need additional sections. The point is to
capture what was decided in a form that's useful downstream.

## Fresh review

After the summary, offer a fresh review if the design would be hard to reverse or
crosses a module or service boundary. Run it only if the user accepts.

Give a subagent the requirements, the decisions and interface without the reasoning
behind them, and the paths of the relevant code. Ask it only for ways the design
could fail to meet the requirements, or to say that it found none.

The reviewer has not seen the conversation, so check each finding against the code
and what was agreed. Report the ones that hold up, and update the summary with what
the user decides.
