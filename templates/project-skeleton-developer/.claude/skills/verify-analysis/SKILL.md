---
name: verify-analysis
description: Check an analysis against reality before reporting it. Use after building or changing anything in R/core, when a result looks surprisingly good or bad, and before any result is described as done.
---

# Checking an analysis

"It runs" and "the tests pass" are not evidence that it's right. Try to **break** the result.

## Checks, roughly in order
1. **Counts.** Rows, plots, pixels and dates before and after each filter and join. Explain every change. Many-to-many joins are guilty until proven innocent.
2. **One record by hand.** Follow a single plot or pixel from raw file to final number.
3. **Units and ranges.** Physically possible? Scale factors applied once, not twice?
4. **Place.** Same CRS, extent and alignment? Plot known points on the map and look.
5. **Missing values.** Did an NA become 0, or vanish?
6. **Leakage.** Is anything in the training data also in the test data: the same site, year, or neighbouring pixels? Hold out whole sites or years, not random pixels.
7. **Baseline.** Does it beat something simple, such as last year's value or the mean?
8. **A fake version.** Shuffle the response, or simulate data with a known answer. Does the method find nothing when there's nothing, and the right answer when there is one?
9. **Other reasonable choices.** Rerun with the alternatives in `DECISIONS.md`. Does the conclusion hold?

Pick the ones that could catch a real mistake here. Say which you skipped, and why.

## Undeclared decisions
Ask the `decision-reviewer` agent to compare the code with `DECISIONS.md`. In Posit Assistant, start a **new** conversation in Read-only mode and give it `.claude/agents/decision-reviewer.md`. A reviewer that saw the work being done tends to agree with it.

## Report it
For each check: what you did, what you saw, and what it means. Put failures first. Don't soften them, and don't adjust the analysis until it passes without logging that you did.
