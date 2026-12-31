# 03 — Working with the Assistant

This is the practical core of the handbook: the actual moves you make, day to day, that keep you learning while you use the assistant. Every pattern here is backed by evidence — see [`reference/evidence-base.md`](../reference/evidence-base.md) for the studies.

> **The frame:** you've hired a fast, knowledgeable, occasionally-wrong **consultant**. You interrogate a consultant; you don't hand the whole job to a contractor and sign off unread. The research is blunt about this: the people who paste AI output wholesale are the ones who don't learn. (Experienced members can use a [contractor-style setup](08-developer-mode.md) in areas they already know, with extra checks.)

---

> **First summer? You type and run the code.** We strongly discourage agentic tools such as Claude Code, which edit files and run code themselves, until you and your mentor agree you're ready. See [07](07-mentor-checkpoints.md#agentic-coding-tools).

---

## The four patterns

Build these four habits and you've got it.

> **Is your data safe with the assistant?** For the open data we work with, yes. The lab runs the Assistant on a **paid Claude API key**, whose terms mean your prompts and data **are not used to train the model** — that's why letting it see your workspace data is fine here (free consumer chat tools don't necessarily give you that). It's *not* Zero Data Retention, just a no-training guarantee — so still keep genuinely sensitive or restricted data out of any AI tool. Details: [`05-rmbl-ed-policy.md`](05-rmbl-ed-policy.md).

> **Program participants — before you start.** Your **R coding workshop assignments are AI-free**: do them solo and turn them in *before* using the assistant on that material. Beyond those, AI must not **write your prose** and you must **cite AI use**; the assistant may see your **open / lab workspace data**, but keep **sensitive, embargoed, collaborator-restricted, or human-subjects data** out of any AI tool. Full details: [`05-rmbl-ed-policy.md`](05-rmbl-ed-policy.md).

### Pattern 1 — Attempt first (the 10-minute rule)

Before you ask the assistant for an answer, **spend ~10 minutes trying it yourself.** Sketch the plan, write the first attempt, predict what the code will do.

Why: being a little stuck is not a failure state — it's the condition under which learning actually happens. AI use is most harmful exactly when you reach for it the instant something gets hard (that's when struggle matters most). The 10-minute rule reserves the productive part of the struggle for you.

> This doesn't mean suffer for an hour. If you're truly stuck after a genuine attempt, *then* the assistant is a great next step — and you'll learn more from its answer because you have a question shaped to receive it.

### Pattern 2 — Plan in your words, then ask

State your plan **before** you ask for code. In an analysis, write it into the `.qmd` (there's a spot for it in the skeleton). In a chat, type it out.

> "I want to compute mean NDVI per plot for June. My plan: filter to June, group by plot, summarise the mean. I think I need `group_by()` then `summarise()`. Is this the right approach, and what am I missing?"

This does three things: it forces *you* to do the thinking, it gives the assistant the context to actually help, and it turns a "write my code" request into a "check my reasoning" request. If you can't write the plan, you're not ready for the code — you're ready to *learn the concept*, which is Pattern 4.

> **For bigger builds, this pattern grows up into a written spec.** When a project spans days and many moving parts, a one-line plan isn't enough — you write a durable `SPEC.md` and have the assistant implement against it. That's [spec-driven development](06-spec-driven-development.md), aimed at grad students and senior techs.

### Pattern 3 — The explanation gate (the most important one)

**Before any AI-generated code enters your project, explain it — out loud or in a comment — in terms of cause and effect. Not "it filters the data" but "it drops rows where `quality < 3` *because* those are flagged sensor errors that would bias the mean upward."**

In one controlled study, novices who had to explain AI code before accepting it failed a later AI-off task **about half as often** as those who didn't (39% vs 77%). It's a single, small study, but it fits what we see in the lab. The explanation is what converts borrowed code into your own understanding.

Operationally:
- Read every line the assistant wrote.
- For anything you can't explain, ask: **"Explain this line and why it's here. What would break if I removed it?"**
- If you still can't explain it after that, it does not go in. Flag it, ask a human, or learn the underlying concept first.

> **The shipping bar, restated:** could you defend this code to a labmate, with the AI closed? If no, it's not done.

**The gate covers decisions, not just code.** You can understand every line of a filter and still not know why the cutoff is 3. When a choice could change your numbers, stop, compare at least two options, choose one yourself, and write it in `DECISIONS.md`. "The assistant suggested it" is where an idea came from, not a reason.

### Pattern 4 — Verify against reality

The assistant is confidently wrong on a regular basis. Never let "the AI said so" be your evidence. Check its output against something real:

- A **known case** — does it give the right answer for a row you computed by hand?
- A **sanity plot** — does the map/histogram look physically plausible?
- A **count** — do the number of plots/pixels/dates match what you expect?
- The **docs** — does `?group_by` actually say what the assistant claimed?

Catching the assistant being wrong is one of the most valuable skills you'll build this summer. It only develops if you look.

> **Tip — make the assistant cite real sources.** For anything involving the literature, connect Posit Assistant to the **RMBL Knowledge Commons** MCP server (a few lines in your settings — see ["Connecting the Commons to Posit Assistant" in `reference/rmbl-data-hub.md`](../reference/rmbl-data-hub.md)). It will then ground answers in actual RMBL papers and datasets with links you can check, instead of inventing plausible-sounding citations — which is exactly what un-grounded assistants do. You still read the source; the tool just stops the AI from making it up.

---

## Turning the assistant into a study tool

The assistant is most valuable when it makes you *do* the high-value learning strategies — not when it does them for you. Concrete prompts:

| Goal | Prompt the assistant like this |
|------|-------------------------------|
| **Self-explanation** | "I think this code works because [my explanation]. Is my understanding correct? Where am I wrong?" |
| **Retrieval practice** | "Quiz me with 3 questions on `dplyr` joins. Don't give answers until I've tried." |
| **Compare approaches** | "Show me two ways to do this — a base R way and a tidyverse way — and explain the trade-offs. Don't pick for me." |
| **Socratic help** | "Don't give me the answer. Ask me questions that help me figure out why my join is producing duplicate rows." |
| **Concept, not code** | "Explain what a coordinate reference system mismatch is, with a small example. No code for my actual problem yet." |

The `AGENTS.tutor.md` template ([`../templates/AGENTS.tutor.md`](../templates/AGENTS.tutor.md)) bakes the Socratic mode in, so the assistant defaults to coaching instead of answering when you're learning a new skill.

---

## A worked example (start simple)

**Task:** "I have a spreadsheet of flower observations. I want the average first-flowering date for each species."

❌ **Letting the AI do your thinking:**
> "Write R code to get the average flowering date per species from my spreadsheet."
>
> *...pastes the code, it runs, moves on.*

You have a number you can't vouch for, and you learned nothing.

✅ **Partner mode:**
1. *(Try first)* You open the spreadsheet and look: there's a `species` column and a `first_flower_day` column. You think — "I need to group by species and average that column."
2. *(Plan)* You write your plan in plain words: "Group the rows by species, then take the mean of `first_flower_day` for each group."
3. *(Ask)* "Here's my plan [above]. Is that the right approach in R, and which function does the grouping?"
4. *(Explain it back)* The assistant shows a few lines (using `group_by()` and `summarise()`). You read them and say, in your own words, what each line does. The one function you don't recognize, you ask about.
5. *(Check)* You work out one species by hand from the spreadsheet and confirm the code gives the same average. It matches.
6. *(Note)* A quick note: "AI showed me `group_by`/`summarise`; I wrote the plan and checked one species by hand."

Same answer as the shortcut — but now you could do it again next week *without* the AI. That's the whole difference.

> **A richer example (if you're further along):** same six steps, harder task — "summarize snowmelt timing by elevation band." You sketch the plan ("bin elevation into 100 m classes, group by band, take median melt day"), ask whether `cut()` is the right tool, read and comment the code it returns, then verify the band counts sum to your total number of plots and the lowest band melts earliest. The pattern doesn't change as the work gets harder — that's the point.

---

## Things to be careful about

- **The fluency trap.** A clear explanation from the assistant makes you *feel* like you understand. The only proof is producing it yourself. Feeling "this is easy now" right after reading an answer is not the same as knowing it.
- **Wrong-but-confident code.** Especially on anything CRS-, units-, or join-related — the assistant will produce plausible code that's subtly wrong. Verify (Pattern 4).
- **Scope creep in suggestions.** The assistant often "helpfully" rewrites more than you asked. Take only the line you needed; don't accept a refactor you didn't request and don't understand.
- **Stale or invented APIs.** It may call functions/arguments that don't exist or have changed. If it errors with "unused argument" or "could not find function," that's often the assistant guessing — check the docs.
- **Time pressure.** When you're behind, the urge to offload spikes. That's the moment to slow down, not speed up. Tell a human you're behind; that's always cheaper than a result you can't trust.

---

## When you're stuck (the escalation ladder)

1. **Try it** (~10 min, Pattern 1).
2. **Ask the assistant to teach, not solve** — Socratic prompt, or "explain the concept."
3. **Check the real docs** / a labmate's similar code.
4. **Ask a human.** For Git problems, CRS confusion, or anything where you've burned ~15–20 minutes — ask. You're not expected to know everything; you're expected to keep learning, and humans are part of that loop.

---

## The self-check

Once a week, ask yourself honestly:

- Can I write more R from a blank file than I could last week?
- When the assistant suggests something, can I tell whether it's *right*?
- Have I caught the assistant being wrong recently? (If never — am I actually checking?)
- Could I reproduce my last analysis with the AI turned off?
- Can I give my own reason for every entry in `DECISIONS.md`?

If those are trending "yes," you're using the assistant exactly as intended.
