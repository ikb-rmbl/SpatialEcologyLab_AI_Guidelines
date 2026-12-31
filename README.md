# Spatial Ecology Lab — AI Assistant Guidelines

How we use AI assistants (the Posit Assistant in RStudio or [Positron](https://positron.posit.co/), or any tool that reads `AGENTS.md`) to **learn faster** — not to skip the learning.

> **The whole idea in one line:** the assistant is a **tutor, not a ghostwriter.** Use it to learn faster, never to think less. **If you can't explain it, you don't ship it.**

---

## 🚀 Start here (3 minutes)

You do **not** need to read this whole repo to begin. Do these three things:

1. **Set up your tools** — follow the [onboarding checklist](checklists/onboarding-checklist.md) (RStudio or Positron, R, Git/GitHub). ~1 afternoon.
2. **Start your project** from a ready-made starter — see your track below.
3. **Try the assistant as a tutor:** ask it to *explain* something or *quiz you*, instead of asking it to do the task for you. That one habit is most of what we're after.

That's it. Come back to the handbook as questions come up — it's a reference, not a reading list.

---

## Pick your track

Most things in this repo are optional depending on where you are. Find yourself below.

### 🌱 New to coding / data science
*(most first-summer undergrads)*

- Start your project from **[`templates/project-skeleton-tutor/`](templates/project-skeleton-tutor/)** — the assistant is set up to *coach* you.
- Read just two short docs, as you go: **[working with the assistant](handbook/03-working-with-the-assistant.md)** and **[Git basics](handbook/01-git-and-github.md)**.
- Log choices that affect your results in `DECISIONS.md`, and explain them at your **[weekly check-in](handbook/07-mentor-checkpoints.md)**.
- **Hold off on agentic tools like Claude Code.** You type and run the code this summer, until you and your mentor agree you're ready.
- Skip the rest for now. You'll know when you need it.

### 🚀 Comfortable with R and Git already
*(graduate students, senior technicians)*

- Start from **[`templates/project-skeleton-teammate/`](templates/project-skeleton-teammate/)** — the assistant is more direct, and set up for bigger builds.
- Read the full handbook, including **[writing your own `AGENTS.md`](handbook/02-writing-agents-md.md)** and **[spec-driven development](handbook/06-spec-driven-development.md)**.

### 🛠️ Directing AI agents that write most of the code
*(advanced graduate students, staff, team leaders, in areas you know well)*

- Start from **[`templates/project-skeleton-developer/`](templates/project-skeleton-developer/)** — the agent builds; you own the decisions, the checks, and what gets reported.
- Read **[developer mode](handbook/08-developer-mode.md)** first. You move up to it from teammate mode, one area at a time.

> Not sure which? Start with 🌱 tutor mode — it's easy to switch up later, and choosing it with your supervisor is part of the first-week check-in.

---

## The handbook (read what you need, when you need it)

| Doc | When you need it |
|------|------------------|
| [00 — Start here](handbook/00-start-here.md) | **Everyone**, once — the *why*, in 10 minutes |
| [03 — Working with the assistant](handbook/03-working-with-the-assistant.md) | **Everyone** — the core day-to-day habits |
| [01 — Git & GitHub](handbook/01-git-and-github.md) | **Everyone**, week one — saving and sharing your work |
| [07 — Weekly check-in & changing modes](handbook/07-mentor-checkpoints.md) | **Everyone** — 10 minutes a week with your mentor |
| [04 — Documenting AI use](handbook/04-documenting-ai-use.md) | When you produce a result or report to share |
| [02 — Writing an `AGENTS.md`](handbook/02-writing-agents-md.md) | When you want to tune how the assistant helps you |
| [05 — RMBL Ed program policy](handbook/05-rmbl-ed-policy.md) | If you're in the RMBL Undergraduate Program |
| [06 — Spec-driven development](handbook/06-spec-driven-development.md) | Advanced: bigger pipelines/packages (grad students, senior techs) |
| [08 — Developer mode](handbook/08-developer-mode.md) | Advanced: when an agent writes most of the code |

**Look-up references (not reading material):** [lab context & glossary](reference/lab-context.md) · [RMBL Data Hub tools](reference/rmbl-data-hub.md) · [a leaner Positron](reference/positron-lean-layout.md) · [the research behind our approach](reference/evidence-base.md)

**Templates** (the starters above already include the ones you need): [`AGENTS.tutor.md`](templates/AGENTS.tutor.md) · [`AGENTS.starter.md`](templates/AGENTS.starter.md) · [`AGENTS.developer.md`](templates/AGENTS.developer.md) · [`DECISIONS.md`](templates/DECISIONS.md) · [`PROJECT-BRIEF.md`](templates/PROJECT-BRIEF.md) · [`SPEC.md`](templates/SPEC.md) · [data tracking](templates/data-tracking/) (where big datasets live)

---

*Maintained by the Spatial Ecology Lab. The defaults assume R in RStudio or Positron; the ideas transfer to Python or any assistant. Suggestions welcome — open an issue or a pull request (that's good Git practice anyway).*
