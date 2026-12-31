---
name: diagnose
description: Find and prove the root cause of a bug, wrong result, test failure, crash, flaky test or slowdown. Use when something fails, hangs, slows down or returns something unexpected and the cause is not proven, such as when the user gives a command or request and asks why it behaves that way. Use it even if the user asks only for a fix or the cause looks obvious. Not for typos or errors whose message names the exact fix.
---

Find the cause and prove it. The result is an explanation, not a fix, so do not edit the
project. Most causes can be proven by reading the code and running it as it is.

## 1. Reproduce

Read the whole error and check what changed recently. Then find one command that fails
because of this bug, and run it. Do not settle on a cause before you have it. If the user
gave you one, start with it as given. Otherwise try, in rough order:

1. A test that reaches the bug
2. The program or an HTTP request with a fixed input
3. A small harness around the code, or a replay of captured input
4. The same input through a working and a broken version, bisecting between them

If the command changes data, run it against a local instance or ask first.

The command must check the symptom the user reported, not just any failure. Make it
fast and repeatable: fix the time and random seed, and cut unrelated setup. For an
intermittent bug, repeat it or add load locally until it fails often enough that a pass
means something.

If you cannot reproduce it, stop. Say what you tried and what the evidence suggests,
marked as unproven. Ask for what is missing, such as access, a log or a captured request.

## 2. Reduce

Remove inputs, config and steps one at a time, rerunning the command after each, until
everything left is needed for the failure. Skip this if the case is already small.

## 3. Explain

Trace a bad value back to where it first went wrong. The line that fails is often not the
one at fault.

List the plausible causes, most likely first, each with a prediction that could prove it
wrong: "if X is the cause, then input Y will not fail". Include more than one unless the
evidence already rules out the rest. Tell the user the list and carry on without waiting.

Test the predictions with the least effort that settles them:

1. Read the code, logs, history and the source of dependencies.
2. Run the code unchanged with different inputs, settings or versions. For a slowdown,
   measure and profile.
3. Only if more than one cause still fits, change the code in a temporary copy, one
   thing per run. If the bug does not appear in a copy, tell the user which change would
   settle it instead of making it.

The cause is proven when it explains every symptom and a result that would have ruled it
out did not occur. If the list runs out, return to step 1 with what you learned.

## 4. Report

- The cause, with `file:line`, and how it leads to each symptom
- The evidence that proved it, and the command that reproduces it. If that command needs
  a file you wrote, keep the file outside the project and give its path
- Other places with the same mistake
- Anything still unproven

Stop there. Do not write, suggest or offer a fix unless the user asked for one. If they
did, start it only now, as a separate step.
