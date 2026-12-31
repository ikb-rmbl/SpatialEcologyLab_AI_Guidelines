---
name: checkpoint
description: Wrap up a work session by updating STATUS.md, listing what needs a person, and running a short explain-back. Run at the end of a session or before a meeting.
disable-model-invocation: true
---

# Checkpoint

## 1. Bring the record up to date
- Compare the work since the last checkpoint with `DECISIONS.md`. Add anything missing as `provisional`, and say that you'd missed it.
- Rewrite `STATUS.md`. Keep it to one page. Include what didn't work.
- Run `Rscript scripts/check_ready.R` and report the output as it is.

## 2. Show what needs a person
List open and provisional decisions, the ones that affect results most first. For each: the choice, the main alternative, and what it changes.

## 3. Explain-back (offer it; the person can skip)
Ask **three questions, one at a time**, about the decisions that matter most:
- Why this and not the alternative?
- What would you expect to see if it were wrong?
- What would happen to the result if we changed it? They predict, then you run it.

Wait for each answer. If it's incomplete, point to the walkthrough section that covers it. Don't grade, and don't answer for them.

This is practice. The person dates "Explained without AI" in `DECISIONS.md` themselves, after explaining it to another person with the assistant closed.
