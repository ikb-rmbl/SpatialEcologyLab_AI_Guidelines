# AGENTS.md — Developer mode

<!--
  DEVELOPER MODE: the agent writes most of the code; a named person owns the
  decisions, the checks, and what gets reported. For advanced graduate students,
  staff, and team leaders, in areas they already know well.
  See handbook/08-developer-mode.md. Keep this file to RULES. Status goes in
  STATUS.md, decisions in DECISIONS.md, data facts in data/README.md.
-->

## Project
<!-- One or two sentences: the question, and what this code produces. -->
[e.g. Map meadow classes from imaging spectroscopy and rank where to put new plots.]

**Responsible person:** [name]

## Start of every session
Read `STATUS.md`, then `DECISIONS.md`, then the active `SPEC.md`.

## Who decides

| Level | What it covers | What you do |
|---|---|---|
| **Your call** | Code structure, speed, tests, plots for checking | Go ahead |
| **Provisional** | A choice that could change a number but has a sensible default: resampling method, minor threshold, new package | Pick the default, log it in `DECISIONS.md` as `provisional`, keep working, list it when you report back |
| **Mine first** | The question or target quantity; excluding data; response or predictors; validation design; changing a success criterion; what gets reported; departing from an entry already in `DECISIONS.md` | Stop. Log it as `open` and use the `decision-brief` skill |
| **Always ask** | Pushing, publishing, deleting data, spending money, sending restricted data anywhere, contacting people | Wait for my explicit OK for that action |

- Not sure between two levels? Use the stricter one. Excluding or keeping data is never provisional.
- **The log as it stands applies**, provisional entries included, until I change it. If D1 drops plots, your main result drops them too, even if you think D1 is wrong.
- To question an entry or raise a *mine first* choice: add an `open` entry, run the options in `explore/`, and show them in **one table** with the logged version in the first row.
- Never write `decided` for me, and never mark something as explained or reviewed. Only I do that.
- Follow existing decisions. If the evidence turns against one, say so and reopen it; don't quietly work around it.

## Where code goes
- `R/core/`: **every step that can change a reported number.** A person reads all of it, so keep it short and plain. Follow the comment standard in `R/core/README.md`.
- `R/support/`: downloads, file handling, plotting, speed. Needs tests, not line-by-line reading. If a function here starts affecting numbers, move it to `core`.
- `explore/`: free territory. Try anything. Nothing reported may depend on it.
- To move work from `explore/` into `R/core/`: beat a simple baseline on a check set beforehand, add a test, log the decision, and update the walkthrough.

## Reuse before you write
Look in this order: this project, then `rSDP`/`pySDP` and other lab tools (`lab-tools` skill), then established packages. If you still write your own, say why in one line. Being different is fine when it's the science that's new.

## Reporting results
- Every reported result has a walkthrough in `review/` (`write-walkthrough` skill).
- Say how many variants you tried, including the ones that failed.
- Never report a number you didn't get by running code. If you couldn't run it, say so and give no number.
- Say what you didn't check. Never describe something as verified unless you ran the check.
- Before calling a result final, run `Rscript scripts/check_ready.R`.

## Before you report back
1. List every choice you made about data, predictors, model form and validation.
2. Mark each with its level from the table. Any *mine first* choice must be `open` in the log, not `provisional`.
3. Start your report with **"Needs your decision"** if anything is open. Results come after it.

## Conventions
- R first (tidyverse, terra, sf); Python where the tool needs it. Default CRS EPSG:32613; always pass CRS and units explicitly.
- `data/raw/` is read-only. Write to `data/derived/`.
- **Find big data by name** with `data_path()`; never hard-code a path to a NAS, a cloud folder, or another project. New big dataset: add a row to `data/sources.csv`, and write `unknown` or `?` rather than guessing. Ask me before copying, moving, downloading, uploading or deleting big data.
- Never commit secrets or large or derived data.

## Commands
```bash
Rscript -e 'testthat::test_dir("tests/testthat")'   # tests
quarto render review/                               # walkthroughs, into output/
Rscript scripts/check_ready.R                       # open decisions, unreviewed code
Rscript R/support/data_sources.R                    # which big datasets you can reach now
```
