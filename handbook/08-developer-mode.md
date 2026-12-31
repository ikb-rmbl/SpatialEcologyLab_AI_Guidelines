# 08 — Developer Mode: When the Agent Writes Most of the Code

> **Who this is for.** Advanced graduate students, staff, and team leaders, in areas they already know well. If you couldn't tell a wrong answer from a right one in this area, use [tutor or teammate mode](02-writing-agents-md.md) instead. It's not for a first summer.

Elsewhere this handbook says to treat AI as a consultant, not a contractor. **Developer mode is a contractor.** That only works the way it does with a real one: a written scope, inspections along the way, and a named person who answers for the result.

Think of sending a skilled field crew out with your protocol. You don't watch every measurement. You do write the protocol, decide what counts as a plot, check the datasheets, and put your name on the paper.

---

## What changes, and what doesn't

| | Tutor | Teammate | Developer |
|---|---|---|---|
| **Who writes the code** | You | Both | Mostly the agent |
| **What you read** | Every line | Every line | Decisions, walkthroughs, and all of `R/core/` |
| **What you must be able to explain** | The code | The code and the decisions | Each decision, its alternatives, and how you'd know it was wrong |

**The rule is still: if you can't explain it, you don't ship it.** Here "it" is every decision and every reported result, not every line of plumbing.

---

## Why the focus is on decisions

- **The same question gets different answers.** In a study of 3,200 agent runs, two identical runs of the newer model reported the same estimate 1% of the time. ([Cunningham et al. 2026](https://arxiv.org/abs/2612.16805))
- **A finished report can hide the choices.** Agents given different personas often reached opposing conclusions from the same data, and 78% of those analyses still passed majority expert review. ([Miao et al. 2026](https://arxiv.org/abs/2607.01507))
- **Fixing the test in advance helps, at a price.** Telling agents to use a set significance level that counted every model tried cut false positives from 16–44% to 0–3%. They also missed more real effects. ([Liu 2026](https://arxiv.org/abs/2611.04070))

These are preprints from economics, finance and social science, not ecology. The problem they describe, many defensible analyses and one reported result, is one we know well.

---

## Who decides what

| Level | Examples | What the agent does |
|---|---|---|
| **Agent's call** | Code structure, speed, tests, plots for checking | Goes ahead |
| **Provisional** | Resampling method, minor thresholds, a new package | Picks a sensible default, logs it, keeps going |
| **Yours first** | The question; excluding data; response and predictors; validation design; success criteria; what gets reported; departing from a settled decision | Stops, or shows the options side by side without choosing |
| **Always ask** | Pushing, publishing, deleting data, spending money, sharing restricted data | Waits for your OK, each time |

Provisional decisions let work continue while you're in the field. **Review them in batches, before they pile up.** None may sit behind a reported result.

---

## How to review code you didn't write

Reading raw code without context is slow, and it's easy to nod along. Adding lots of comments isn't the answer: a comment can be wrong or out of date while the code runs fine. So the work is split in three.

1. **`R/core/` is small, and you read all of it.** It holds only the steps that can change a reported number. Each function starts with a short header: what it does, what one row is, which decisions it carries, and how it could be quietly wrong.
2. **A walkthrough gives you the context.** It's one short document per reported result, about 10 minutes to read. It runs the real code on the real data and shows what goes in and out of each step, follows one record by hand, and shows what other choices would have given.
3. **Everything else gets tests and spot checks.** Pick one piece of `R/support/` now and then and look closely.

**How to read a walkthrough:** make each prediction *before* you open the answer. If you're surprised, stop there. Surprise is either a bug or something you didn't understand, and both matter.

Then settle the decisions and sign with `Rscript scripts/sign_review.R "Your Name"`. The signature records which version of the code you read. If the code changes, `scripts/check_ready.R` asks for a new review.

---

## Don't reinvent the wheel; do explore

**For the routine parts,** the agent looks in your project first, then lab tools such as `rSDP`/`pySDP`, then established packages. The `lab-tools` skill lists what we use for what. Custom code needs a one-line reason.

**For the science,** `explore/` is free territory. The agent can try anything there, and logs what failed as well as what worked. To move into `R/core/`, a new method has to beat a simple baseline on a check you set beforehand.

**For long unattended runs,** agree on a charter first: goal, budget, fixed scorecard, held-out data, and when to stop. There's a template in `explore/README.md`.

---

## What the setup can and can't do

| Safeguard | How strong |
|---|---|
| Agent's file tools can't edit `data/raw/` or sign a review | Blocked by settings. A script the agent runs could still do it, so keep a separate copy of irreplaceable data |
| Pushing to GitHub | Claude Code asks you first. Posit Assistant is blocked, so you push yourself |
| Stopping for your decisions, logging choices | Instructions only. Agents sometimes miss or mislabel one |
| `decision-reviewer`, an independent read-only agent | Good at finding unlogged choices. Not a replacement for you |
| `check_ready.R` | Checks that the paperwork is complete, not that the science is right |

---

## Moving up from teammate mode

One area at a time, agreed with your mentor or team lead:

- [ ] I've written a spec for this kind of work with success criteria someone else could check.
- [ ] I've caught an agent making a consequential mistake here, and can say how.
- [ ] I can list the main decisions in this kind of analysis before any code exists.
- [ ] I know what a wrong answer would look like.

Go back to teammate mode if you notice yourself signing walkthroughs you didn't read, if provisional decisions are piling up, or if you're using a method you couldn't defend.

Graduate students keep the [weekly check-in](07-mentor-checkpoints.md). Bring the walkthrough and the open decisions.

---

## Using and changing it

Start from [`templates/project-skeleton-developer/`](../templates/project-skeleton-developer/). It includes a small worked example, from raw data to signed review.

| Skill | What it does |
|---|---|
| `lab-tools` | Points the agent to existing lab tools |
| `decision-brief` | Brings you a choice with options, trade-offs and a recommendation |
| `verify-analysis` | Tries to break a result before you see it |
| `write-walkthrough` | Writes the document you review |
| `/checkpoint` | Updates the status page, lists what needs you, and quizzes you if you like |

These are plain text files in `.claude/skills/`. Open them, argue with them, change them. When an agent makes the same mistake twice, fix the rule, not just the result, and send the change back to this repo so the next project gets it.

Keep `AGENTS.md` to rules. In [one evaluation](https://arxiv.org/abs/2602.11988), agents followed specific instructions well, but general overviews of the project didn't help and context files raised costs by over 20%. Status, decisions and data facts each have their own file.
