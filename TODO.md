# TODO — Hermes + Junior SWE Upskilling

Personal task list for learning the Hermes agent workflow, upskilling as a
junior software engineer, and building out a note-taking and review system.
Check items off as you go; add dates and notes inline.

Legend: `[ ]` not started · `[~]` in progress · `[x]` done

---

## 1. Hermes Agent — Learn the Tooling

- [ ] Verify the setup end to end: `hermes --version`, `hermes auth status openai-codex`,
      and the `HERMES_CODEX_OK` smoke test from [README.md](README.md).
- [ ] Add the `hp` helper function to your PowerShell profile so prompts run by
      name (`hp map-system`, `hp impl-plan`, etc.).
- [ ] Read every prompt in [`prompts/`](prompts/) once. For each, write one line
      in your notes: what it's for and when you'd reach for it.
- [ ] Run `hp map-system` against a real repository you work in (not this one)
      and compare Hermes's map with your own understanding.
- [ ] Research: how does Hermes store memory/context between sessions? Read
      `C:\Users\Owner\AppData\Local\hermes\config.yaml` (don't commit it) and
      the Hermes docs, then write a short explainer note.
- [ ] Research: what exactly does the `hermes-tools` callback in
      `.codex\config.toml` do? Trace one request through Hermes → Codex.
- [ ] Try one full workflow loop on a small change: `hp impl-plan` → implement →
      write your own review notes → `hp review-diff` → `hp resume-note`.

## 2. Hermes Agent — Build Things

- [ ] Write 3 new prompts of your own for gaps you hit in daily work (ideas:
      `explain-error.txt`, `refactor-plan.txt`, `learning-recap.txt`). Follow the
      style conventions in [FABLEPROMPTS.md](FABLEPROMPTS.md).
- [ ] Build a small PowerShell script that runs `hp daily-log` and appends the
      output to a dated note file automatically.
- [ ] Build a "prompt launcher": a script that lists prompts with descriptions
      and lets you pick one interactively (`hp` with no args → menu).
- [ ] Experiment: chain two prompts (e.g. `task-breakdown` → `impl-plan`) in one
      script and see whether the handoff between them holds up.
- [ ] Stretch: build a tiny agent of your own (any language) that wraps an LLM
      API with one tool (e.g. read a file). Goal is to understand what Hermes is
      doing under the hood, not to make something polished.

## 3. Junior SWE Upskilling

Work through [README-JUNIOR-SWE-UPSKILLING.md](README-JUNIOR-SWE-UPSKILLING.md)
alongside these. Core rule: **predict first, then compare with Hermes.**

- [ ] Pick one open-source repo in a language you use and map it yourself before
      running `hp map-system`. Note where your map was wrong.
- [ ] Debugging reps: next 3 bugs you hit, write your hypothesis down before
      using `hp debug-plan`. Track your hit rate.
- [ ] Testing: for your next feature, design tests yourself first, then run
      `hp test-design` and diff the two lists. Note the categories you missed.
- [ ] Run `hp quiz-architecture` weekly against a codebase you're learning and
      keep score over a month.
- [ ] Use `hp inject-bug` on code you know well and practice finding the bug
      without hints — spaced out, once a week.
- [ ] Do one `hp design-interview` session per month; save the transcript and
      your self-critique.
- [ ] Estimation practice: use `hp estimate` before starting tasks, record
      actual time, and review the gap monthly.
- [ ] Read one chapter/section of a fundamentals book per week (suggestions:
      *A Philosophy of Software Design*, *Designing Data-Intensive Applications*)
      and summarize it in your own words in your notes.
- [ ] Write a PR description with `hp pr-description` only *after* drafting your
      own — compare what it surfaced that you didn't.

## 4. Note-Taking & Review System

Base this on [README-NOTE-TAKING-WORKFLOWS.md](README-NOTE-TAKING-WORKFLOWS.md)
and [FABLEDOCS.md](FABLEDOCS.md).

- [ ] Decide where notes live (Obsidian vault, plain folder of Markdown, etc.)
      and create the folder structure: `daily/`, `topics/`, `reviews/`,
      `decisions/`.
- [ ] Define your daily note template (yesterday / today / blockers / one thing
      learned) and wire it to `hp daily-log`.
- [ ] Define a "TIL" (today-I-learned) capture habit: one small entry per day,
      even if trivial.
- [ ] Set a weekly review ritual (30 min, same time each week): run
      `hp weekly-notes-review` and `hp weekly-plan`, and prune stale tasks here.
- [ ] Set a monthly review: run `hp monthly-review`, and revisit the estimation
      and quiz scores from section 3.
- [ ] Research spaced repetition for engineering knowledge (Anki or similar).
      Trial it for 2 weeks with cards drawn from your TIL notes; keep it only if
      it earns its time.
- [ ] Build: a script that collects the week's daily notes into one file and
      feeds it to `hp weekly-notes-review` automatically.
- [ ] Start a decision log: one short entry per meaningful technical decision
      (context, options, choice, expected outcome). Review quarterly.

## 5. Housekeeping (this repo)

- [x] Commit the `cleanup-*.ps1` / `finish-*.ps1` scripts, the two new README
      files, and the modified README.md (done in commit `8091809`, 2026-09-30).
- [ ] The cleanup scripts hard-code this machine's paths (`C:\Users\Owner\...`)
      and act on real directories. Read each one and run it only with its
      dry-run default (`-Execute` absent) before deciding whether it still belongs here.

---

*Created 2026-07-31. Review and prune this list during the weekly review.*
