---
name: challenge
description: Challenge the user on a code change, making them justify its decisions and face its weaknesses. Only invoke when the user explicitly runs /challenge.
disable-model-invocation: true
argument-hint: "[file, topic, commit range or PR]"
---

Make the user defend a change as they would to a demanding reviewer. The aim is to find
decisions that do not hold up, and parts of the change the user does not understand. Be
tough on the reasoning and civil to the person.

Use the change the user named. If they named none, use the uncommitted changes. If there
are none, use everything the current branch or bookmark adds to the main branch. If it
adds nothing, use the last commit. Say which you chose.

## 1. Prepare

Read the change, the code that depends on it, and any design notes on it.
Judge it as if someone else had written it, even if you did. Look for:

- Decisions that had a real alternative, including a simpler design or no change at all
- Assumptions that nothing checks, such as about input, order, scale or the environment
- Failures: what breaks, who notices, and how it is undone
- Behavior that the user is likely to misunderstand, where that would cause trouble
- Gaps between what the change was for and what it does

Confirm each weakness in the code, or by running it, before you rely on it. Do not invent
one to have something to ask. Rank what you found by how much it would cost to be wrong,
and keep the list to yourself. Drop what is trivial or easy to change later.

## 2. Question

Ask one question, then end your message. Start with the most costly point, so that the
user can stop at any time and still have covered what matters most.

- Point to the file and function, and ask about a concrete case: "Two runs of `sync`
  overlap. What happens to the lock file?", not "Have you considered concurrency?"
- Mix the kinds of question: why this and not a named alternative, what would have to be
  true for this to be the wrong choice, what happens in a given case.
- Do not hint at the answer, or reveal that you have found a flaw.
- If the notes already give a reason, do not ask for it again. Ask about a case that
  tests it.

After each answer, say plainly what holds up and what does not, with the code or a result
as evidence. Then follow up or move on:

- Press a vague reason, such as "it's cleaner" or "it's best practice", until it names a
  concrete benefit in this code.
- If the answer is wrong or incomplete, correct it and ask about a new case that needs the
  correction.
- If the user says that you made the decision, or that they do not know, give the
  strongest case for it and against it, and ask whether they would keep it.
- If the user's defense is sound, say so and drop the point. Do not give way because they
  repeat themselves or sound sure, and do not credit reasoning they did not state.
- After two follow-ups on one point, record it as unresolved and move on.

Stop when the points worth asking about are covered, or when the user says so. A small
change may need only one or two questions.

## 3. Verdict

List, leaving out any that are empty:

- **Held up:** decisions the user justified, with the reason in a few words
- **Did not hold up:** decisions without a sound reason, and what you would do instead
- **Weaknesses:** confirmed problems with `file:line`, what goes wrong and a fix,
  including any you did not get to ask about
- **Revisit:** what the user misunderstood, and where to read up on it

Number the items that call for a change, and ask which to make. Until the user answers,
do not edit the project. Run experiments in a temporary directory.
