# <Project Name>

> One sentence: what scientific question does this project answer?

<!--
  DEVELOPER-MODE starter project. An AI agent writes most of the code; a named
  person owns the decisions, the checks, and what gets reported. For advanced
  graduate students, staff, and team leaders, in areas they already know well.
  Read handbook/08-developer-mode.md first. Not sure? Use the teammate skeleton.
-->

**Responsible person:** <name>
**Started:** <month year>

## What's here

| Path | Contents | Who reads it |
|------|----------|--------------|
| `DECISIONS.md` | Choices that affect results, and who settled them | You, every session |
| `STATUS.md` | One page: where things stand, what needs a person | You, every session |
| `review/` | Walkthroughs: one short document per reported result | You, before reporting |
| `R/core/` | Every step that can change a reported number | You, every line |
| `R/support/` | Plumbing | Tests and spot checks |
| `explore/` | Free territory for trying ideas | When curious |
| `PROJECT-BRIEF.md`, `SPEC.md` | The question; the build and how you'll know it works | You write these |
| `analysis.qmd` | The write-up, in your words | You write this |
| `data/README.md` | Where data came from, units, CRS, who may see it | You check this |
| `data/sources.csv` | Where big datasets live. See what you can reach: `Rscript R/support/data_sources.R` | You check this |
| `AGENTS.md`, `.claude/`, `.posit/` | The agent's rules, skills, and limits | Read once; change as you learn |
| `scripts/` | `check_ready.R` (anyone), `sign_review.R` (people only) | |

## The working loop

1. **You** write the brief and spec, including how you'll know it worked.
2. **The agent** builds. It logs small choices as provisional and stops for the big ones.
3. **The agent** checks its work and writes a walkthrough.
4. **You** read the walkthrough and `R/core/`, settle the decisions, and sign: `Rscript scripts/sign_review.R "Your Name"`.
5. **Anyone** runs `Rscript scripts/check_ready.R` before a result leaves the project.

At the end of a session, type `/checkpoint`.

## Starting your project

- [ ] See the example work: `quarto render review/`, then open `output/review/01_example_first_flowering.html`.
- [ ] Fill in `PROJECT-BRIEF.md`, `data/README.md`, and the top of `AGENTS.md`.
- [ ] Delete the example: `R/core/first_flowering.R`, `tests/testthat/test-first_flowering.R`, `data/raw/example_visits.csv`, D1 in `DECISIONS.md`. Keep the walkthrough until you've written your own.
- [ ] Run `renv::init()` to record package versions.
- [ ] Posit Assistant only: trust the folder, or it ignores these rules and skills.
