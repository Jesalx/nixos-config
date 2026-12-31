---
name: quiz-me
description: Quiz the user on a code change to test their understanding of it. Only invoke when the user explicitly runs /quiz-me.
disable-model-invocation: true
argument-hint: "[file, topic or change]"
---

Quiz the user on the file, topic or change they named. If they named none, use the
change made in this conversation, then `jj diff`, then `jj diff -r @-`.

1. Read the code. Pick up to three decisions that would cause the most trouble if
   the user misunderstood them. Do not list them.
2. Ask one question about the first, then end your message. Give no hints or
   example answers. Ask the user to predict a result, trace a path, or compare the
   design with an alternative. Point to the file and function instead of pasting
   the code.
3. After the answer, say plainly what was right, wrong or missing. Do not credit
   reasoning the user did not state. Support corrections with the code or by
   running it. If the answer exposes a flaw in the code, say so.
4. If the answer was wrong or incomplete, ask one follow-up that applies the
   correction to a new case. Then move on, whatever the result.
5. Repeat for the rest, then name the one thing the user should revisit.

Do not edit the project. Run experiments in a temporary directory.
