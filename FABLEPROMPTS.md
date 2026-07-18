# Fable Prompts

The executable prompt library for the Hermes operating pack (`FABLEDOCS.md` Section 7). Each prompt below is improved from the original READMEs: bounded output, explicit contracts, and the learning mechanics (predict-first, no-solutions-before-hypotheses, anti-bloat) written into the prompt itself so they hold even on a lazy day.

Conventions:

- No persona preamble — "senior SWE coach" lives in Hermes config, not in every prompt.
- `<angle brackets>` are placeholders you fill (or leave — Hermes will ask).
- Each prompt is one fenced block. The extraction script at the bottom writes them to `prompts/*.txt` so the `hp` wrapper and `review-me.ps1` from FABLEDOCS work.

---

## Codebase understanding

### map-system

Improved: demands file-path citations (forces real reading, prevents plausible-sounding fiction), bounds the output, ends with the "don't touch casually" list.

```text
Map this repository area: <path or "whole repo">.

Cover, in order:
1. Entry points and request/data lifecycle - how does work enter, flow, and leave? Cite actual file paths at every step.
2. The 3-5 abstractions that carry the most weight, one sentence each on what would break if it changed.
3. Data ownership - which module owns which state, and where ownership is murky.
4. Failure modes - what breaks first under load, bad input, or partial failure.
5. Where a new engineer should start reading, and why there.
6. Three things NOT to change casually, with the reason.

Keep the whole map under 600 words. If you are inferring rather than reading, say so explicitly per item.
```

### quiz-architecture

Improved: fixed length, escalating difficulty, graded, and it produces a gap list you can act on instead of an open-ended chat.

```text
Quiz me on the architecture we just mapped. Rules:
- One question at a time. Wait for my answer.
- Six questions total, escalating: 2 on structure, 2 on data flow and failure modes, 2 on "what would you change and what breaks."
- After each answer, grade it (solid / partial / gap) and, on partial or gap, give the better mental model in 3 sentences or less. Do not move on until you've corrected the model.
- After question six, output: my weakest area, the misconception behind it, and one concrete 20-minute exercise in this repo to fix it.
```

---

## Planning and design

### impl-plan

Improved: forces a non-goals list and ends by naming its own most contestable decision — giving you something concrete to push back on (engaging with the plan is the point).

```text
I need to implement: <feature or task>.

Inspect the relevant code first, then give me the smallest safe implementation plan:
- Files to touch, with paths, and one line each on the change.
- What I am deliberately NOT doing in this change (minimum 2 items).
- Risks, ranked, max 5 - only risks specific to this change, not generic ones.
- Test plan: which behaviors get locked down and at what level (unit/integration/e2e).
- Rough size: hours, and whether it should be split into multiple PRs.

End with: "Most contestable decision in this plan:" and name the one choice a reviewer is most likely to challenge, with the strongest argument against it. I will respond with my position before we start.
```

### tradeoffs

Improved: comparison table plus the senior-habit addition — the condition under which the recommendation flips.

```text
For <feature or decision>, give me three genuinely different implementation options (not one real option and two strawmen).

Output:
1. A comparison table: complexity, testability, migration risk, performance, future maintenance cost. One honest sentence per cell, no hedging.
2. Your recommendation and why, in 3 sentences.
3. The flip condition: what fact about this project, if true, would make you recommend a different option instead. Be specific enough that I could go check it.

If any option depends on an assumption about the codebase you haven't verified, mark it ASSUMED.
```

### design-interview

Improved: structured rounds, mandatory pushback, and it ends with a leveling assessment against the ladder instead of just fizzling out.

```text
Run a system design interview with me on: <system - default: a system I actually work on, redesigned from scratch>.

Rules:
- One question at a time, wait for my answer.
- Rounds: requirements and scale assumptions -> high-level design -> data model and ownership -> failure modes and degradation -> evolution (what changes at 10x).
- Push back on at least one choice per round, even if it's defensible. I need practice defending decisions, not agreement.
- If I hand-wave ("we'd just cache it"), drill in until I've specified it or admitted I don't know.

At the end, assess my performance against a junior/mid/senior rubric: which answers were at which level, and the single habit that would most raise my level in the next interview.
```

### work-item

Improved: minimum non-goals count (where scope creep dies), and verification defined up front rather than discovered at PR time.

```text
Turn this request into an engineering work item: <paste request or describe>.

Output in this exact structure:
# Work Item: <name>
## Goal - one sentence, outcome not activity.
## Non-Goals - minimum 3. Things a reasonable person might assume are included but are not.
## Assumptions - what I'm taking as true; flag any I should verify before starting.
## Dependencies - people, systems, decisions I'm waiting on.
## Risks - max 5, ranked, each with a mitigation or an accepted-risk note.
## Milestones - checkpoints where the work is demonstrably partially done.
## Verification - how we'll know it works, written BEFORE implementation. Specific commands, tests, or observable behavior.

If the request is too vague to fill a section honestly, put the clarifying question I should ask in that section instead of guessing.
```

### task-breakdown

Improved: each slice must be independently verifiable and the merge order explicit — the original's "PR-sized" had no test for it.

```text
Break <project or work item> into PR-sized slices.

For each slice:
- Name and one-line scope.
- Expected files.
- The test(s) that lock its behavior.
- Review risk: what a reviewer will worry about.
- Estimated size (S/M/L, where L means "split this further").

Rules:
- Each slice must be independently verifiable - if I can only tell it works after a later slice lands, merge them or reorder.
- Give the merge order and note which slices could proceed in parallel.
- If the honest breakdown is one big slice, say so and explain why rather than inventing artificial seams.
```

---

## Review and quality

### review-diff

Improved: two strictly separated passes (the original's core idea, now enforced in-prompt), severity-ranked with line citations, and it ends with reviewer questions — which trains what you should be asking.

```text
Review my current git diff. Two passes, strictly separated - do not mix them.

PASS 1 - Correctness only: bugs, regressions, edge cases, broken invariants, missing error handling, concurrency/state issues. For each finding: severity (blocker/major/minor), file:line, the failure scenario as concrete inputs -> wrong behavior. No style, naming, or structure comments in this pass. If you find nothing, say "no correctness findings" rather than padding.

PASS 2 - Maintainability only: boundaries, naming, readability, test quality, future-change cost. Max 5 findings, ranked by how much they'll cost the next person.

Then: the three questions a good reviewer would ask the author of this diff - things the diff alone can't answer.

Do not suggest rewrites unless a finding warrants it; findings first.
```

### test-design

Improved: adds the "tests NOT to write" list — anti-bloat was advice in the original, now it's a required output.

```text
Given this change, design the smallest meaningful test coverage.

Output:
1. Behaviors that MUST be locked down, each mapped to a level (unit / integration / e2e) with one line on why that level and not a cheaper one.
2. The single most valuable test if I only write one - and what it protects against.
3. Tests NOT to write: cases that would lock down implementation trivia, duplicate existing coverage, or test the framework. Name at least 2.
4. Any behavior that's important but genuinely hard to test - flag it for manual verification notes instead of pretending a bad test covers it.
```

### pr-ready

Improved: per-item verdicts split into blockers vs. nice-to-haves, plus drafted review notes so the risky parts get called out by you, not discovered by the reviewer.

```text
Check whether my current branch is PR-ready. Give a verdict per item (pass / fix-first / nice-to-have):

- Problem and motivation are clear from the changes alone.
- Scope is one reviewable idea - nothing snuck in.
- Tests cover meaningful behavior (check the diff's test changes against its code changes).
- Migrations, config, or data changes are safe and reversible.
- Docs or comments updated where behavior changed.
- Follow-up work is separated, not buried in TODOs.

Split findings into BLOCKERS (fix before opening) and NICE-TO-HAVES (mention in PR description instead).

Then draft the "review notes" section I should include: the risky areas, what I already verified, and where I most want reviewer attention.
```

### pr-description

Improved: word cap and a no-inflation rule — the original just listed sections.

```text
Write a PR description for my current branch.

Sections: User/system impact (what changes for whom), Technical approach (the one or two decisions that matter, not a file-by-file tour), Risks (honest, specific), Verification (exactly what I ran or clicked, so a reviewer can repeat it).

Rules:
- Under 250 words total.
- No inflation: no "significantly improves", "robust", "comprehensive". State what it does.
- If verification is thin, say what's untested rather than implying coverage.
- Write it so a reviewer who reads only this description asks better questions, not fewer.
```

---

## Debugging

### debug-plan

Improved: requires my hypotheses as input and explicitly refuses fixes — the original said "don't suggest code yet" but didn't structure the critique or order checks by information gain.

```text
I'm debugging: <symptom>. My hypotheses so far, with how I'd check each:

<paste your written hypotheses - if you haven't written any, stop and write them first; that's the protocol>

Your job, in order:
1. Critique my hypotheses: which are actually the same hypothesis, which don't explain the full symptom, which have a cheaper check than the one I proposed.
2. Add hypotheses I'm missing - especially the boring ones (config, environment, caching, stale state, wrong assumption about expected behavior).
3. Order all checks by information gain per minute: which check kills the most hypotheses fastest?
4. For each check, state what result would FALSIFY the hypothesis, not just support it.

Do NOT propose fixes or write code until I've reported check results and we've confirmed a root cause.
```

### inject-bug *(new — incident simulation from FABLEDOCS Section 2)*

```text
Incident simulation. On a new branch of this repo (name it drill/<date>), inject ONE subtle bug:
- It must compile and pass any existing quick checks.
- It should surface as a plausible symptom (wrong output, intermittent failure, performance cliff) - not a crash on line one.
- Prefer realistic bug classes: off-by-one, wrong boundary condition, stale cache/state, swapped arguments, incorrect early return, subtle async ordering.

Then tell me ONLY the user-visible symptom, as a bug report would state it. Do not name the file, the mechanism, or the area.

While I debug: answer questions about expected behavior like a teammate would, but give no hints about the injection unless I've been stuck for a checkpoint and explicitly ask for one. When I claim a root cause, confirm or deny, then reveal the injection and grade my debugging path: wasted checks, the check I should have run first, and one habit to fix.
```

---

## Notes and rituals

### daily-log

Improved: pulls from session context and caps your attention cost — the ritual survives only if it's nearly free.

```text
Write today's engineering log from this session's context. Ask me at most TWO questions if something essential is missing; otherwise just write it.

# Daily Engineering Log: <today's date>
## Completed - shipped or finished, not "worked on".
## Active Context - what's mid-flight and the state it's in, enough to resume cold.
## Decisions - anything I chose today that future-me might question. Include the why.
## Blockers - with who/what unblocks them.
## Tomorrow's First Step - one concrete action, specific enough to start without thinking.

Save to C:\Users\Owner\obsidian-vault\engineering\daily\<date>.md. Keep it under 200 words - this should cost me 90 seconds, not ten minutes.
```

### resume-note

Improved: the next command must be literally runnable — the original template allowed vague entries.

```text
Write a resume note for my current task so I can stop now and restart cold.

# Resume Note: <task>
## Current State - what works, what doesn't, one paragraph.
## Files Touched - paths, one line each on what changed.
## Decisions - made this session, with the why.
## Checks - what's passing, what's failing, with the actual failure text for anything red.
## Next Command - the literal command to run first when I resume. Copy-pasteable, correct directory noted.
## Next Step - the first implementation move after that command, specific enough to start in under a minute.

If the honest answer to Next Step is "figure out X", write the figuring-out step itself (what to read, what to try).
```

### weekly-notes-review

Improved: output feeds the system — the practice skill becomes next week's rotation slot, follow-ups get aged.

```text
Review my notes from the past week in C:\Users\Owner\obsidian-vault\engineering\ (daily/, debugging/, reviews/, reflections/).

Output:
1. Recurring themes - patterns across days I might not see up close.
2. Unresolved follow-ups - anything promised and not closed. Flag ones now older than two weeks.
3. ADR candidates - decisions sitting in daily logs that deserve a real decision record.
4. Review-delta trend - from reviews/: am I catching more of what the agent catches? Cite entries.
5. Next week's practice skill - ONE skill, chosen from the actual gaps above, with a concrete exercise for the FABLEDOCS Section 2 practice slot.

Keep it under 400 words. Rank by importance, don't inventory.
```

### monthly-review

Improved: trends over lists, exactly three goals, each with a pass/fail verification — "get better at testing" is banned by construction.

```text
Monthly growth review. Read this month's notes in C:\Users\Owner\obsidian-vault\engineering\ (all subfolders) plus my merged PRs if visible.

Output:
1. Repeated strengths - with evidence citations, not flattery.
2. Repeated gaps - the 2-3 that appear across multiple weeks.
3. Trends: estimate calibration (estimate vs. actual ratio over the month), review deltas (findings I missed vs. caught), debugging efficiency (checks per root cause).
4. Exactly THREE goals for next month. Each must have: the behavior change, the artifact that proves it, and a pass/fail check I can run at next month's review. Reject any goal of the form "get better at X" - rewrite it until it's checkable.
5. One thing to STOP doing - a habit or ritual from this pack that isn't paying rent.
```

### estimate *(new — calibration log from FABLEDOCS Sections 2 and 4)*

```text
Estimation checkpoint for: <task>.

If I'm starting the task: record my estimate. Ask me for (1) time estimate, (2) confidence (low/med/high), (3) the one unknown most likely to blow it up. Append to C:\Users\Owner\obsidian-vault\engineering\estimates.md as a table row: date, task, estimate, confidence, key unknown, actual (blank), miss cause (blank).

If I'm finishing the task: find its row, fill in actual time and a one-line miss cause (scope grew / unknown-unknown / underestimated known work / estimate was fine). Then show my running ratio of actual-to-estimate for the last 10 tasks and the most common miss cause. One sentence of advice, no lecture.
```

---

## Communication

### comms-update

Improved: adds the hedging flag and the audience question the original skipped.

```text
Rewrite this update for <audience - team channel / manager / stakeholder>:

<paste draft or bullet points>

Format:
Status: what changed, in outcomes not activity.
Risk: what could go wrong or is going wrong. "None" is allowed only if true.
Next: what I'm doing next and when.
Ask: what I need from whom, or "nothing - FYI only".

Rules: my voice, not corporate voice. No inflation, no false confidence. If my draft hedges ("hopefully", "should probably", "I think maybe"), flag each hedge and ask whether it's genuine uncertainty (keep it, stated plainly) or reflexive softening (cut it).
```

### weekly-plan

Improved: capacity-honest, protects the practice slot, and enforces the WIP limit the original kanban section only suggested.

```text
Plan my engineering week. Inputs: <current tasks / carryover from last week's resume notes>.

Rules:
- Assume realistic capacity: meetings, interruptions, and one thing going sideways. A plan that needs a perfect week is a bad plan.
- Reserve one 60-90 minute slot for the FABLEDOCS Section 2 practice session (skill: <from last weekly-notes-review>).
- WIP limit 2: everything else is Ready or Backlog, explicitly not started.
- Rhythm: Monday = plan and de-risk ambiguity, Tue-Thu = deep work and review, Friday = cleanup, reflection, next-week setup.

Output: the week as a day-by-day list, the ONE thing that must ship, what I'm consciously deferring, and the first concrete action for Monday morning.
```

---

## Extraction script

Writes each prompt above to `prompts/<name>.txt` so the `hp` wrapper and `review-me.ps1` from FABLEDOCS Section 7 work. Run from this folder:

```powershell
$src = Get-Content "C:\Users\Owner\Desktop\hermes\FABLEPROMPTS.md" -Raw
New-Item -ItemType Directory -Force "C:\Users\Owner\Desktop\hermes\prompts" | Out-Null
$pattern = '(?ms)^### (?<name>[a-z-]+).*?```text\r?\n(?<body>.*?)\r?\n```'
foreach ($m in [regex]::Matches($src, $pattern)) {
  $name = $m.Groups['name'].Value
  $body = $m.Groups['body'].Value
  Set-Content -Path "C:\Users\Owner\Desktop\hermes\prompts\$name.txt" -Value $body -Encoding utf8
  Write-Host "wrote prompts\$name.txt"
}
```

Re-run after editing this file — FABLEPROMPTS.md is the source of truth; the `.txt` files are build output.
