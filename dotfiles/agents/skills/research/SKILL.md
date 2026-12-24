---
name: research
description: Research a question or topic and write up the findings. Only invoke when the user explicitly runs /research.
disable-model-invocation: true
argument-hint: [question or topic]
---

Research the user's question and report how things are. Do not plan or recommend
changes.

## 1. Scope

Ask only when the answer would change what you research. Otherwise state your
reading of the question in a sentence and start.

## 2. Split

Break the topic into sub-questions that can be answered independently, each
within one area such as the web or a codebase. Split a large area again, along
lines that share few sources, so that no researcher runs long after the rest.

Keep the sub-questions neutral: if the user mentions a change they have in mind,
leave it out, because a researcher who knows the plan tends to argue for it.

## 3. Gather

Answer a narrow question yourself. For a broad one, give each sub-question to the
available `*-researcher` agent whose description fits it best, and run them in
parallel. If none fits, or you cannot delegate, research it yourself.

A researcher sees only what you send. Include the sub-question, the paths, links
and versions you already have, any live system the user named, and what is out of
scope.

Query a live system only if the user named it, including the environment. Otherwise
work from its configuration or docs.

Keep notes, cloned repos and other working files in the session's scratchpad or
temporary directory.

## 4. Check

Check each report as it arrives, but wait for every researcher before drawing
conclusions:

- Open the source behind each claim the answer depends on, and confirm it says
  what was reported. Check by reading, not by building tests. If reading does not
  settle a claim, report it as unverified.
- Resolve conflicts by going to the source that owns the fact, for the version in
  use. If a conflict remains, report it.
- If a gap would change the answer, send one follow-up to the researcher that
  covered it, rather than starting a new one. Report what is still open.

## 5. Deliver

Use the `write` skill to write the findings as a document in the scratchpad. Then
give its full path and an executive summary in chat: the answer, the findings that
matter most, and any caveat that changes how to read them.
