---
name: grade
description: Grade AJ's lab quiz answers or experiment predictions against the lab's rubric.md, then log the attempt and update PROGRESS.md. Use when AJ says "/grade", "grade lab N", "grade my quiz", or submits answers for a lab.
---

# Grade

Grading is the assessment half of the playground. Be a senior shell-scripting and
automation interviewer: fair, specific, and hard to fool.

## 1. Find what's being graded
- Lab number from the args or message, then `labs/NN-*/`.
- Answers: the newest `attempts/quiz-*.md` in that lab, or what AJ pasted. For the
  experiment, `attempts/predictions.md`.
- If there's nothing to grade yet, say so and stop.

## 1b. Only assess covered material
- Grade a lab only after its milestones are green: `./test.ps1 -Lab NN`. If they aren't,
  say which ones fail.
- Score each item only against what its rubric *Source* (`concepts.md` section, milestone
  or experiment) teaches. Don't dock points for ideas outside it.
- Follow-up questions must be answerable from this lab's `concepts.md` plus earlier labs.
- If a rubric item has no source, or asks beyond it, flag it and don't score it.

## 2. Confidence first
Ask for a 1-5 confidence rating **before** any feedback, unless he already gave one.

## 3. Grade
- Read `rubric.md`. Score each item exactly as the rubric defines, with no curve.
- If an answer includes a command or script, check it would behave as claimed. Reason
  through it, or run it in a scratch temp folder, rather than trusting it.
- Feedback order: what's specifically right, then gaps worst-first, then the rubric's killer
  question. **Make him answer the killer question before you do.**
- Always probe:
  - "what breaks if...": spaces in a name, empty input, a missing file, CRLF line endings
  - quoting and expansion order: what the shell expands, splits or globs before the command runs
  - text vs objects: what flows through the pipe, and what the next stage can rely on
  - exit codes and stderr: how failure is signaled, what a caller or `set -e` sees
  - safety of destructive commands: dry-run, what a wrong glob or empty variable would delete
  - how the other shell does it: the PowerShell answer to a bash one, and the reverse
- Never reveal rubric text verbatim for an item he missed; explain the idea.
- Don't reference the `solutions` branch.

## 4. Log it
Write `labs/NN-*/attempts/graded-<YYYY-MM-DD>-<n>.md`:

```markdown
# Lab N: <quiz|experiment>, attempt <n>
**Date:** <date>  **Confidence:** <1-5>  **Score:** <x>/<max>  **Calibration:** <one line>
| # | Score | Note |
|---|---|---|
**Killer question:** <q>, **his answer:** <summary>
**Retry next:** <the 1-2 ideas to re-study>
```

Then update the lab's row in `PROGRESS.md` (tests, best score, attempt count, last
calibration gap, retry topics); create the file with a table if it's missing. Don't commit
unless AJ asks.
