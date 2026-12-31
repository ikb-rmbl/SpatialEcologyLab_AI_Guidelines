# Decision log

<!--
  One entry for every choice that could change your numbers or your conclusions.
  Same log as the tutor and teammate modes, with extra fields because the agent
  makes some choices for you.

  Status is one of:
    open                          waiting for the responsible person
    provisional                   the agent picked a default and kept going
    decided by <name>, <date>     a person has settled it
    withdrawn                     no longer used

  Agents may add entries and set "open" or "provisional". Only a person writes
  "decided by" or fills in "Explained without AI".
  scripts/check_ready.R reads the Status and Explained lines, so keep their wording.
-->

**The rule:** a result isn't ready to report while any decision here is open, provisional, or not yet explained.

## Assistant mode

| Date | Mode | For which work | Agreed with |
|------|------|----------------|-------------|
| <date> | developer | <area, e.g. "image processing pipeline"> | <mentor or team lead> |

## Decisions

### D1: Drop plots with fewer than 3 visits (example, delete when you start)
- **Status:** provisional
- **Options considered:** keep all plots; drop < 2 visits; drop < 3 visits
- **Why this one:** with 1 or 2 visits, "first flowering" is mostly "first time we looked"
- **Who proposed it:** AI
- **Variants tried:** 3 (see `review/01_example_first_flowering.qmd`)
- **Where in the code:** `R/core/first_flowering.R`, `drop_sparse_plots()`
- **How it was checked:** tests; walkthrough step 1
- **Explained without AI:** not yet
