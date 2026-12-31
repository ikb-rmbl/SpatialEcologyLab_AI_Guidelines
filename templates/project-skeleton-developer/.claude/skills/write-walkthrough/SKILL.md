---
name: write-walkthrough
description: Write or update a review walkthrough, the short document a person uses to review code that produces a reported result. Use when a result is ready for review, or when code in R/core behind an existing walkthrough has changed.
---

# Writing a walkthrough

A walkthrough lets a scientist who hasn't seen the code review **one reported result in about 10 minutes**. Start from `review/01_example_first_flowering.qmd`.

## Must have
1. **The claim**, with its number computed by code. Which decisions it rests on, and what hasn't been checked.
2. **The data:** what one row or pixel is, with units.
3. **The real code**, shown with `#| file: R/core/<file>.R`. **Never paste a copy.** If the code is too long to show, shorten the code.
4. **Each step on the real data:** rows or pixels before and after, and a small table, plot or map.
5. **A prediction** before at least one key result, with the answer folded.
6. **One record followed by hand**, from raw to final. Choose an awkward one, not the prettiest.
7. **What if we'd chosen differently?** Every variant tried, not just the winner.
8. **Two or three questions** that can only be answered by someone who understood it.

## Style
- Plain field language. Define any software or statistics term in a few words.
- Explain why each step exists. The code already shows what it does.
- Point the reader to the weakest part. Don't sell the result.
- If it's running past 10 minutes, split it into two results.

## Finish
Render with `quarto render review/<file>.qmd` and look at the output. Tell the person it's ready. **Don't run `scripts/sign_review.R`;** the signature means a person read it.
