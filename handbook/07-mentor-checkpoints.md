# 07 — Weekly Check-in, Explain-back, and Changing Modes

> **Who this is for.** Students and mentors both. The student brings the decision log; the mentor picks what to talk about.

`AGENTS.md` asks the assistant to behave like a tutor. It can't tell whether you understood. The usual way things go wrong is quiet: the code runs, the figures look good, and weeks later nobody can say why the analysis was done that way. A short weekly conversation catches that while it's still easy to fix.

---

## The weekly check-in (10 of your 30 minutes)

**Bring:** your `DECISIONS.md`, and one figure or result from this week. **Close the assistant.**

| Time | What happens |
|---|---|
| 2 min | **AI use.** What did you use it for this week? Where did it help, and where was it wrong? "I didn't use it" is a fine answer. |
| 6 min | **Explain-back.** The mentor picks one decision from the log and one chunk of code. You explain both. |
| 2 min | **Wrap up.** Date the decisions you explained. Choose one thing to firm up by next week. |

### Good explain-back questions
- Why this choice and not the other one?
- What would happen to the result if you changed this number or removed this line? *Predict first, then run it.*
- What does one row of this table represent, before and after the join?
- How would you know if this were wrong?

The prediction question is the most useful one. It's possible to approve a plan, or repeat an explanation, without understanding it. It's much harder to predict what the code will do.

### If you can't explain something
That's a normal result, not a failure. Leave it marked *not yet*, and work it out before anything that depends on it gets reported. The fix is usually to rebuild that step by hand, or to choose again.

---

## If you use little or no AI

That's a legitimate way to work, and you get the same check-in. The risk is different: getting stuck alone. Use the two minutes of "AI use" to talk about **where you got stuck and for how long**. If you're regularly stuck past 20 minutes, plan more help: a labmate to pair with, a worked example, or time together on R basics.

---

## Agentic coding tools

An **agentic** tool edits your files and runs code itself, often many steps at a time. Claude Code and Codex work this way. So does Posit Assistant, unless its settings stop it.

**If this is your first summer, we strongly discourage agentic tools.** Stay in tutor mode, where you type and run the code. In a [54-student study](https://arxiv.org/abs/2607.26375), people using a coding agent finished their first task better than people using a chatbot, and understood their own code less. (It's a preprint about web pages, not ecology, but it matches what we've seen.)

The tutor skeleton backs this up with settings that stop Posit Assistant and Claude Code from editing files or running code. You could switch those off. Please talk to your mentor instead.

---

## Moving from tutor to teammate mode

You move up **for one area of work at a time**, such as "data cleaning" or "plotting," not for everything at once. You and your mentor agree on it in a weekly check-in when you can say yes to all four:

- [ ] I can write this kind of code from a blank file, without AI.
- [ ] My last two explain-backs had no decisions I couldn't explain.
- [ ] I've caught the assistant being wrong, and can say how I noticed.
- [ ] I can name the checks I'd run on this kind of result.

**To make the change:**
1. Add a row to the "Assistant mode" table in `DECISIONS.md`.
2. In `AGENTS.md`, name the area where the assistant can now be direct. If you've moved up for the whole project, replace the file with the [teammate version](../templates/AGENTS.starter.md).
3. For work in that area, delete or loosen `.posit/assistant/settings.json` (and `.claude/settings.json` if you'll use Claude Code). These settings cover the whole project, so put them back when you return to an area you're still learning.
4. Read [06 — Spec-driven development](06-spec-driven-development.md) before your first big build.

**After teammate mode** comes [developer mode](08-developer-mode.md), for advanced graduate students and staff. It has its own criteria.

**Moving back is normal.** Do it when you start something new, or when two check-ins in a row turn up decisions you can't explain.

---

## For mentors: signs that someone is losing the thread

- The log is empty but the analysis has grown.
- Most entries say "AI" under *who proposed it*, with one option considered.
- "Why" reads like the assistant wrote it.
- There's far more code than last week, or methods you've never discussed.
- They can describe *what* the code does but not *why*, or can't predict what a change would do.

Respond with help, not penalties. If admitting "I don't know why" costs something, people stop admitting it. Agree on one decision to rebuild by hand, and look at it together next week.
