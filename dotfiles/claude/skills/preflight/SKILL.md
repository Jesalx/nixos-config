---
name: preflight
description: Simplify the current changes, review them for bugs and vulnerabilities, then fix what the user picks. Only invoke when the user explicitly runs /preflight.
disable-model-invocation: true
argument-hint: "[low|medium|high|xhigh|max]"
---

Clean up and review the current changes.

Always run all three skills in full, however small the change.

1. Check whether the working copy has changes, then run the `simplify` skill.
2. Run the project's checks. If simplifying broke one, fix that before going on.
3. Run the `code-review` and `security-audit` skills on the result at the same time, and
   wait for the findings of both. Pass `code-review` an effort level only if the user gave
   one. Pass `security-audit` nothing, unless the working copy had no changes before step
   1. In that case, ask it to review everything not yet on the main branch, including
   uncommitted changes.
4. Read the tests for risky new logic, such as branching, parsing, security, data writes
   or a bug fix, and check that one would fail if it broke. Add each missing test to the
   findings.
5. Open the code behind each finding, merge duplicates and drop the ones that do not hold
   up. Mark any that you cannot settle as needing verification.
6. Report what was simplified, the check results and the numbered findings, each with
   `file:line`, what goes wrong and a recommendation. Ask which to fix, then stop.

After the user answers, make those fixes and rerun the checks. Do not start another
review.
