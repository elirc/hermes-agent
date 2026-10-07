# Fable Docs: Improved Hermes README Pack

> **Status (2026-10-06):** this is a proposal. The README files it says it "replaces" are still the live docs. What exists in the repo today: `prompts/` (20 files, generated from `FABLEPROMPTS.md` and in sync with it). What does **not** exist in the repo: `PLAN.md`, `review-me.ps1`, the profile functions, and the scheduled tasks; the snippets below are what you would create. Paths under `C:\Users\Owner\obsidian-vault\` are this machine's note vault.

Revised versions of each README in this folder. Same topics, rebuilt around three fixes the originals lacked:

1. **Anchored to real work.** The weekly loop runs on actual projects (GitJira sprint PRs, aihelper, this machine's repos), not hypothetical "pick a feature area."
2. **Executable, not copy-paste.** Recurring prompts live in files and run via wrappers or scheduled tasks. A ritual you must remember is a ritual you'll drop.
3. **Enforced learning mechanics.** Self-prediction before agent output is the actual learning mechanism. It's gated by scripts, not willpower.

---

## Section 1: Index (replaces README.md)

### Hermes Agent Operating Pack

This folder is the operating system for using Hermes to level up from junior to mid/senior SWE.

**Files:**

- `FABLEDOCS.md` — this pack.
- `PLAN.md` — the actual plan: baseline self-assessment, 12-week schedule, metrics. *(Create this first — see Section 2.)*
- `prompts/` — one prompt per file, runnable via `hermes -z "$(Get-Content prompts\<name>.txt -Raw)"`. *(Extract from Section 7.)*

**Start here:**

1. Verify setup (Section 6 quickstart).
2. Write `PLAN.md` — 30 minutes, once (Section 2).
3. Set up the wrappers and scheduled rituals (Section 7).
4. Run the weekly loop starting Monday.

The rule that governs everything else: **Hermes output you consume before forming your own answer is entertainment, not training.** Predict first, compare second, log the gap.

---

## Section 2: Upskilling (replaces README-UPSKILLING-MID-SENIOR-SWE.md)

### The Upskilling Plan, Not a Prompt Library

The original doc described habits. This version turns them into a schedule with artifacts and measurements. Growth means changing how you read systems, make tradeoffs, reduce risk, and communicate — Hermes is the high-frequency feedback loop, not the answer machine.

#### Step 0: Baseline (do once, in PLAN.md)

Score yourself 1–5 on each ladder item, honestly, with one sentence of evidence per score:

**Junior → Mid:** finishes scoped tasks independently · understands surrounding code before editing · writes tests that protect behavior · asks better questions earlier · communicates blockers clearly · debugs without thrashing.

**Mid → Senior:** reasons across systems · reduces ambiguity for others · makes tradeoffs explicit · spots long-term maintenance risk · mentors through feedback · turns vague goals into executable plans · handles production concerns (migrations, observability, incidents) · estimates and calibrates.

The last two items were missing from the original ladder. They gate senior more often than code quality does.

#### The Weekly Loop (anchored)

One GitJira sprint PR per week is the default vehicle — it exists, it has an answer key, and it simulates a team codebase. Substitute a real work task when one is available; the loop is identical.

| Day | Activity | Artifact |
| --- | --- | --- |
| Mon | Map the system area, write estimate + tradeoff note | `tradeoff-note.md` with 2–3 options compared |
| Tue–Wed | Implement with tests. Debug under protocol (below). | The PR branch |
| Thu | **Self-review first**, then Hermes review, then answer key. Log deltas. | `MY-REVIEW.md` + delta log |
| Fri | Reflection + estimate calibration + next week setup | Learning reflection in vault |

#### Enforced mechanics

- **Review gating:** run Hermes review only through `review-me.ps1`, which refuses until your own review file for the current branch (`reviews\<branch>-my-review.md` in the vault, see Section 7) exists and is non-trivial. Your review taste grows from the *diff between your findings and the agent's*, nowhere else.
- **Debugging protocol:** before asking Hermes anything about a bug, write hypotheses + a falsifying check for each into the debugging journal. Then ask Hermes to critique the plan — not to solve the bug. Grade your hypotheses afterward.
- **Estimation:** every task gets a written estimate Monday. Friday's reflection records actual vs. estimate. Track the ratio; a mid→senior signal is that ratio stabilizing near 1 while task ambiguity increases.

#### Practice modes (one deliberate session per week, rotating)

1. **System reading** — `prompts/map-system.txt` on an unfamiliar repo area, then `prompts/quiz-architecture.txt`. Target: form a load-bearing mental model in under 30 minutes.
2. **Reviewing others' code** — review a GitJira answer-key PR (or any substantial OSS PR) cold. Write your review, then compare against Hermes and the merged outcome. Reviewing beats writing for building judgment.
3. **Design interview** — `prompts/design-interview.txt`: Hermes plays interviewer, one question at a time, pushes back on your choices. Ground it in a system you actually know.
4. **Incident simulation** — have Hermes inject a subtle bug into a branch of gitjira-app without telling you where. Debug it under the protocol. This covers the production-skills gap cheaply.

#### Monthly review (scheduled, not remembered)

A scheduled task runs `prompts/monthly-review.txt` against the notes vault. It must output: repeated strengths, repeated gaps, estimate-calibration trend, review-delta trend (are you catching more of what Hermes catches?), and exactly three specific goals — the "one integration test per backend feature" kind, not "get better at testing."

#### Anti-patterns (unchanged in spirit, now enforced)

- Accepting generated code you can't explain → the Thu self-review requires you to explain every hunk in `MY-REVIEW.md`.
- Asking for solutions before defining the problem → the debugging protocol front-loads problem definition.
- Measuring growth by output volume → the monthly review measures deltas and calibration, not PR count.
- Letting Hermes write in your voice unreviewed → comms prompts produce drafts you must edit before sending; never pipe directly.

---

## Section 3: SWE Use Cases (replaces README-SWE-USE-CASES.md)

### Daily Use Cases, Deduplicated

The original overlapped heavily with the upskilling doc. This version keeps only the day-to-day operational uses; learning-oriented uses live in Section 2. Every prompt referenced here is a file in `prompts/` (Section 7), not prose to copy.

**Before writing code** — `prompts/impl-plan.txt`: smallest safe implementation plan with files, risks, tests. Read the plan, then *disagree with one thing in it* before starting; if you can't, you haven't engaged.

**Before opening a PR** — `prompts/pr-ready.txt` via the gating script. Checks: problem clarity, scope, meaningful tests, risky areas called out, verification documented, follow-ups separated.

**When debugging** — `prompts/debug-plan.txt`, only after your written hypotheses (Section 2 protocol). Hermes critiques and extends your failure map; it does not replace it.

**For test design** — `prompts/test-design.txt`: smallest meaningful coverage, split by unit/integration/e2e risk. Explicitly instructs against locking down implementation trivia.

**For documentation and handoff** — `prompts/pr-description.txt`, `prompts/resume-note.txt` (see Section 5). These are the highest ROI, lowest risk uses — summarization of work you already understand.

**Learning a new codebase** — `prompts/map-system.txt` first, then targeted follow-ups: highest-risk files, core abstractions, conventions, what not to change casually.

**Cross-checking the reviewer:** Hermes's review ceiling is its model's. On important diffs, run the same diff through a second agent (Claude Code `/code-review` on this machine) and compare. Where the two reviews disagree is precisely where your judgment breaks the tie — that's a feature.

**Automation now means automation** — the original listed "automation ideas"; those are implemented as scheduled tasks in Section 7: morning repo status, Friday note review, monthly growth review.

---

## Section 4: Note Taking (replaces README-NOTE-TAKING-WORKFLOWS.md)

### Notes With a Home

The original defined good templates and no storage location, which made the review rituals impossible — "review my notes from this month" needs notes somewhere machine-readable.

**The vault:** `C:\Users\Owner\obsidian-vault\engineering\` is the single write target.

```text
engineering/
  daily/          YYYY-MM-DD.md          (daily log)
  debugging/      YYYY-MM-DD-<issue>.md  (debugging journal)
  decisions/      NNN-<slug>.md          (ADRs)
  reflections/    YYYY-Www-<task>.md     (learning reflections)
  reviews/        <branch>-my-review.md  (self-reviews + deltas)
  meetings/       YYYY-MM-DD-<topic>.md
```

Templates live in the vault as Obsidian templates, not in a README. Hermes writes into these paths directly (it has filesystem access; point it at the vault in the prompt or via `hermes-tools`).

**Keep the original's five core formats** — daily log (Completed / Active Context / Decisions / Blockers / Tomorrow's First Step), debugging journal (Symptom / Hypotheses / Evidence / Root Cause / Fix / Prevention), ADR, meeting notes, learning reflection. They were the strongest part of the original pack. Two additions:

- **Review delta log** (new): after each Thu review cycle, one entry: findings I made / findings Hermes made that I missed / findings I made that Hermes missed / false positives. This file is the direct measurement of review taste over time.
- **Estimate log** (new): task, estimate, actual, one-line cause of the miss. Feeds the monthly calibration trend.

**End-of-day is a command, not a habit:** `hlog` (Section 7) runs the daily-log prompt against the session and writes the file. If it takes more than 90 seconds of your attention, the prompt needs tightening, not you.

**Weekly note review is scheduled** (Friday, Section 7). Its output: recurring themes, unresolved follow-ups, decisions that should become ADRs, and one skill to practice next week — which becomes next week's rotating practice mode in Section 2.

---

## Section 5: Organizing Work (replaces README-ORGANIZING-ENGINEERING-WORK.md)

### Attention Management With Fewer Moving Parts

The original was solid but over-tooled for a single person. This version keeps the four pieces that pay rent and drops ceremony.

**1. Intake → work item.** When work arrives, `prompts/work-item.txt`: goal, non-goals, assumptions, dependencies, risks, milestones, verification. The non-goals section is the senior habit — it's where scope creep dies. Store in the vault under `decisions/` if it involved a real choice.

**2. PR-sized task breakdown.** `prompts/task-breakdown.txt`: slices that each fit a reviewable PR with expected files, tests, and review risk. A breakdown whose items can't each be verified independently is a checklist, not a plan — regenerate it.

**3. Resume notes — the highest-value ritual in the original, kept verbatim in spirit.** End every work session with `prompts/resume-note.txt`: current state, files touched, decisions, failing checks, *next command to run*, next implementation step. This is what makes stopping cheap. Bind it to a wrapper (`hresume`) so it costs one command.

**4. Weekly plan, Monday, 15 minutes.** `prompts/weekly-plan.txt` balancing deep work, review work, the Section 2 practice session, and cleanup. Keep the original rhythm: Monday plan, Tue–Thu deep work, Friday cleanup/reflection/setup.

**Dropped or demoted from the original:**

- *Personal kanban* — six columns is a team tool. For one person, the resume note + weekly plan already answer "what's next"; a flat `TODO.md` with a two-item WIP limit covers the rest.
- *Risk register* — right instinct, wrong weight for solo work. Fold it into the work-item template's Risks section; break out a standalone register only for multi-week projects with external dependencies.

---

## Section 6: Quickstart (replaces README-HERMES-CODEX-QUICKSTART.md)

### Hermes + Codex Quickstart

Setup on this machine (unchanged from original):

- Hermes config: `C:\Users\Owner\AppData\Local\hermes\config.yaml` — provider `openai-codex`, model `gpt-5.3-codex`, runtime `codex_app_server`.
- Codex config: `C:\Users\Owner\.codex\config.toml`, with the `hermes-tools` MCP callback registered so Codex turns can reach Hermes tools.

**Verify:**

```powershell
hermes --version
hermes auth status openai-codex
hermes -z "Reply with exactly: HERMES_CODEX_OK"
```

**Two additions the original missed:**

1. **Persona in config, not in prompts.** Half the pack's prompts began "Act as a senior SWE coach." Set that once in Hermes's system-prompt / instructions mechanism (check `hermes config show` for the field; otherwise a per-project instructions file) so every session starts in coach mode. Prompts then carry only the task, not the persona.
2. **Wrappers before first use.** Install the PowerShell profile functions (Section 7) before running the loop. The setup isn't done when `hermes` responds; it's done when `hlog`, `hresume`, and `review-me.ps1` work.

**Hermes vs. Codex directly vs. Claude Code — the actual division of labor:**

- **Hermes**: orchestration, notes, rituals, memory, planning, coaching — everything in this pack.
- **Codex directly**: focused in-repo patching when you just need code fast and the learning loop doesn't apply.
- **Claude Code**: second opinion on reviews and design (cross-check, Section 3), and tasks needing its harness features.

Using two agents on the same diff isn't redundancy — disagreement between reviewers is your calibration signal.

---

## Section 7: Prompts and Automation (new — extracted from all originals)

### prompts/ directory

`prompts/` holds one file per prompt (20 files), generated from `FABLEPROMPTS.md` by its extraction script. Contents distilled from the originals (persona removed — it lives in config now):

| File | Purpose |
| --- | --- |
| `map-system.txt` | Repo area: request lifecycle, abstractions, data ownership, failure modes |
| `quiz-architecture.txt` | One question at a time; on weak answers, explain the gap |
| `impl-plan.txt` | Smallest safe plan: files, risks, tests |
| `tradeoffs.txt` | Three options: complexity, testability, migration risk, performance, maintenance |
| `review-diff.txt` | Two passes: correctness/regressions only, then readability/boundaries/maintenance |
| `debug-plan.txt` | Critique my hypotheses; add falsifying checks; no code yet |
| `test-design.txt` | Smallest meaningful coverage by risk tier; no implementation-trivia tests |
| `pr-ready.txt` | Readiness check: tests, naming, migrations, docs, review notes |
| `pr-description.txt` | User impact, approach, risks, verification |
| `resume-note.txt` | State, files, decisions, checks, next command, next step |
| `work-item.txt` | Goal, non-goals, assumptions, dependencies, risks, milestones, verification |
| `task-breakdown.txt` | PR-sized slices with files, tests, review risk |
| `weekly-plan.txt` | Balance deep/review/practice/cleanup; realistic |
| `daily-log.txt` | Completed, active context, decisions, blockers, tomorrow's first step |
| `weekly-notes-review.txt` | Themes, unresolved follow-ups, ADR candidates, next week's practice skill |
| `monthly-review.txt` | Strengths, gaps, calibration trends, three specific goals |
| `design-interview.txt` | Interviewer mode; one question at a time; push back |
| `comms-update.txt` | Status / Risk / Next / Ask, concise, no inflation |
| `inject-bug.txt` | Incident simulation: plant one subtle bug on a branch, give only the symptom |
| `estimate.txt` | Record an estimate before a task; compare with actual after |

### PowerShell profile functions

```powershell
$HermesPack = "C:\path\to\hermes-agent"   # your clone of this repo
function hp($name) {
  hermes -z (Get-Content (Join-Path $HermesPack "prompts\$name.txt") -Raw)
}
function hlog    { hp daily-log }
function hresume { hp resume-note }
function hplan   { hp weekly-plan }
```

### review-me.ps1 (the gate)

```powershell
# Refuses to show the agent review until your own exists.
$branch = git rev-parse --abbrev-ref HEAD
$mine = "C:\Users\Owner\obsidian-vault\engineering\reviews\$branch-my-review.md"
if (-not (Test-Path $mine) -or (Get-Item $mine).Length -lt 500) {
  Write-Host "Write your own review first: $mine (min ~500 chars)."
  exit 1
}
hp review-diff
Write-Host "`nNow log the delta: what did it catch that you missed, and vice versa?"
```

### Scheduled rituals (Task Scheduler)

| Schedule | Command | Output |
| --- | --- | --- |
| Weekdays 9:00 | `hermes -z` with morning-status prompt over active repo | terminal / daily note |
| Fri 16:00 | `hp weekly-notes-review` over the vault | appended to weekly reflection |
| 1st of month 9:00 | `hp monthly-review` over the vault | `reflections/YYYY-MM-review.md` |

Register with `schtasks` or Task Scheduler GUI; each runs a one-shot `hermes -z` so nothing depends on you remembering the ritual. Hermes also has its own scheduler (`hermes cron list|create|pause|remove`, see `hermes cron --help`); pick one mechanism, not both.
