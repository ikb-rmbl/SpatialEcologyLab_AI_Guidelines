# R/core: the code a person reads

Everything here can change a reported number, so a person reads every line. Agents write it to be **read by a scientist**, not to be clever.

**Each function starts with this header:**

```r
# WHAT      One sentence, in field terms.
# INPUT     What one row (or pixel) is. Units. CRS.
# OUTPUT    What one row (or pixel) is afterwards.
# DECISIONS D3, D7   (entries in DECISIONS.md)
# WATCH     How this could be quietly wrong.
```

**Inside the function:**
- One step per line or pipe stage. No nested one-liners.
- Comment **why**, not what. `# D1: too few visits to see onset` helps; `# filter the data` doesn't.
- Put thresholds in named arguments (`min_visits = 3`), never buried in the code.
- Aim for one screen per function. If it's longer, split it, or move the plumbing to `R/support/`.

Heavy commenting isn't the goal. Comments can be wrong or out of date while the code runs fine. The context for a reviewer lives in the **walkthrough** in `review/`, which runs this code on the real data.
