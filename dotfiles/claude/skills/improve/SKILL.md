---
name: improve
description: Survey a project, or one area of it, and suggest a short ranked list of improvements to its code, features, design or workflow. Only invoke when the user explicitly runs /improve.
disable-model-invocation: true
argument-hint: "[area, goal or question]"
---

Find the few changes that would most improve the project, and let the user choose.
Change nothing until they do.

## 1. Scope

Use the area or goal the user named. If they named none, cover the whole project and
start with what changed recently, since improvements there pay off soonest. Do not
repeat a suggestion that was already done or turned down in this conversation.

Read the project's instructions, README, docs and recent history first. Work out what
the project is for, who uses it and at what scale, because that decides what counts as
an improvement. Treat a choice explained in the docs, comments or commits as settled,
unless the reason no longer holds.

## 2. Look

Cover what fits the project and the request:

- **Problems:** wrong results, lost data, security holes, slowness that users would
  notice, risky code without a test
- **Excess:** dead code, duplication, dependencies or options nobody needs, layers that
  only pass calls through
- **Use:** confusing behavior, output, layout or docs. Run or view the project when
  reading cannot show this, in a temporary copy if that writes files
- **Workflow:** slow, missing or broken checks, and manual steps worth automating
- **Direction:** features or changes the project is already reaching for, such as
  half-built work, one side of a pair (export without import), or something its
  structure makes cheap

Look up how comparable projects handle something only when the answer would change a
suggestion.

## 3. Check

Reopen the source behind each candidate and try to prove it wrong. Keep it only if:

- A problem has a concrete case: this input or situation leads to this bad result.
  Search the whole project, including config and tests, before calling code unused.
- A feature or design idea rests on something specific to this project. Drop ideas that
  would suit any project of its kind.
- The gain is worth the change and the upkeep. Prefer fixes that remove something.

Drop matters of taste, unless the user asked about style or design.

## 4. Report

Give at most five suggestions, numbered in one sequence so that the user can reply "do 2
and 5". Fewer is better, and none is a valid result. List problems before ideas, best
first.

Give each a bold title that says what to change, then two or three sentences: where
(`file:line` for code), and the concrete case or evidence behind it. Mention size or risk
only when it would affect the choice. Leave out how you checked and how you would build
it, since the user can ask.

Then say in a sentence each which one you would do first and what you did not look at.

Finish by asking which to do.
