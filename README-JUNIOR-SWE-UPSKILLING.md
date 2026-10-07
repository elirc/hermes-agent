# Using Hermes to Upskill as a Junior Software Engineer

Hermes can shorten the feedback loop between attempting engineering work and
understanding what good engineering looks like. The goal is not to make Hermes do
every task for you. The goal is to use it as a coach, reviewer, and debugging
partner until you can make stronger decisions without help.

This guide gives you a repeatable learning system built around real tickets,
bugs, code reviews, and pull requests.

## What to Practice

Junior engineers usually improve fastest by strengthening five abilities:

1. **Codebase navigation:** finding entry points, following data, and identifying
   which module owns a behavior.
2. **Task breakdown:** turning a vague request into a small, verifiable change.
3. **Debugging:** testing hypotheses instead of changing code at random.
4. **Testing:** protecting behavior at the cheapest useful test level.
5. **Communication:** making status, risk, decisions, and questions clear.

Hermes can coach all five, but only if you stay intellectually involved.

## The Core Rule: Attempt Before Answer

Before asking Hermes for an explanation, plan, diagnosis, or review, write down
your own answer. Even a rough attempt is useful.

Use this sequence:

1. **Predict:** What do you think the code does? What is probably broken? Which
   files will change?
2. **Ask:** Have Hermes inspect the repository and produce its answer with file
   references.
3. **Compare:** Record what you missed, what Hermes missed, and which assumptions
   were wrong.
4. **Verify:** Confirm important claims by reading code and running tests.
5. **Explain:** Restate the result in your own words.

If you read the agent's answer first, you practice recognition. If you predict
first, you practice engineering judgment.

## Set Up the Prompt Helper

The reusable prompts in this repository live in [`prompts/`](prompts/). Add this
helper to your PowerShell profile:

```powershell
$HermesPack = "C:\path\to\hermes-agent"   # your clone of this repo
function hp($name) {
  $prompt = Join-Path $HermesPack "prompts\$name.txt"
  hermes -z (Get-Content $prompt -Raw)
}
```

Useful learning commands include:

```powershell
hp map-system
hp impl-plan
hp debug-plan
hp test-design
hp review-diff
hp resume-note
```

Run Hermes from the repository you are working in. If a prompt contains a
placeholder, give Hermes the missing task, path, or symptom in the session.

## A Learning Loop for Every Ticket

### 1. Clarify the Request

Before opening files, rewrite the ticket in your own words:

- What outcome should change?
- Who or what observes the change?
- What is explicitly out of scope?
- What would prove the task is finished?
- Which details are ambiguous?

Then run:

```powershell
hp work-item
```

Compare the result with your version. Ask a teammate about product ambiguity;
do not let Hermes invent requirements that only a human stakeholder can decide.

### 2. Map the Relevant Code

Spend 10–20 minutes exploring before requesting a map. Write down:

- The likely entry point.
- The path from input to output.
- Where state is stored.
- The tests closest to the behavior.
- Two files you think are risky to change.

Then run:

```powershell
hp map-system
```

Require file-path evidence. Open every important file it cites and confirm the
claim. Finish by drawing a small flow such as:

```text
HTTP request -> controller -> service -> repository -> database
                         \-> event publisher
```

You should be able to explain the flow without looking at the Hermes response.

### 3. Make Your Own Implementation Plan

Draft a plan before asking for one. Include:

- Files you expect to touch.
- Behavior that will change.
- Behavior that must not change.
- Tests you expect to add or update.
- The biggest unknown.

Then run:

```powershell
hp impl-plan
```

Do not accept the plan immediately. Identify at least one point you disagree
with or need to verify. A plan is a proposal, not proof.

### 4. Implement in Small Steps

Ask Hermes for help at the smallest useful scope:

```text
Inspect <specific files>. I think the next step is <your proposed step>.
Check my reasoning, identify the smallest change, and explain the relevant
convention. Do not rewrite unrelated code.
```

After each generated or suggested change:

1. Read every changed line.
2. Explain why it is needed.
3. Check how errors and edge cases behave.
4. Run the narrowest relevant test.
5. Inspect the diff before continuing.

If you cannot explain a line, do not ship it.

### 5. Debug With Hypotheses

When something fails, create a small hypothesis table before asking Hermes:

| Hypothesis | Why it fits | Fast check | Result that disproves it |
| --- | --- | --- | --- |
| Input is malformed | Failure begins at parsing | Log parsed input | Parsed input is correct |
| State is stale | Restart changes behavior | Bypass cache | Failure remains unchanged |

Then run:

```powershell
hp debug-plan
```

Run checks in order of information gained per minute. Change one variable at a
time. Once you find the root cause, record:

- Why the symptom looked the way it did.
- Which check isolated the cause.
- Which earlier assumption was wrong.
- Which test or safeguard would prevent a repeat.

This is much more valuable than merely saving the final fix.

### 6. Design Tests by Risk

Before seeing Hermes's test suggestions, list:

- The main success behavior.
- Boundary inputs.
- Failure behavior.
- Integration points that could break.
- Existing tests that already provide coverage.

Then run:

```powershell
hp test-design
```

Prefer the cheapest level that proves the behavior:

- **Unit test:** isolated decision-making or transformation.
- **Integration test:** collaboration with a database, queue, filesystem, API,
  framework boundary, or several real modules.
- **End-to-end test:** a small number of critical user journeys.

Avoid tests that only repeat implementation details. A useful test should remain
valid after a reasonable refactor.

### 7. Review Before the Reviewer

Inspect your own diff first. Write down findings under:

- Correctness and regressions.
- Edge cases and failure handling.
- Naming and readability.
- Ownership and module boundaries.
- Missing or weak tests.
- Documentation and rollout risk.

Only then run:

```powershell
hp review-diff
```

Create a review delta:

```markdown
## I found

## Hermes found that I missed

## I found that Hermes missed

## Hermes false positives

## One review habit for next time
```

Over time, the second section should shrink and your false-positive judgment
should improve.

### 8. Communicate and Close the Loop

Use Hermes to improve a draft, not to invent your status:

```powershell
hp comms-update
hp pr-description
hp resume-note
```

Before sending anything, verify that it accurately states:

- What changed.
- What remains.
- What is risky or uncertain.
- What you tested.
- What help you need.

## A Practical Weekly Routine

### Monday: Understand and Plan

- Pick one real ticket or bug as the week's learning vehicle.
- Map the relevant system area.
- Write an estimate and name the biggest unknown.
- Compare two possible approaches.
- Decide what “done” means before coding.

Suggested commands:

```powershell
hp map-system
hp tradeoffs
hp estimate
```

### Tuesday and Wednesday: Implement and Debug

- Work in small, testable changes.
- Keep a debugging journal when blocked.
- Ask Hermes to critique reasoning before asking it to provide a fix.
- End each session with a copy-pasteable next command.

Suggested commands:

```powershell
hp debug-plan
hp test-design
hp resume-note
```

### Thursday: Review

- Review your diff without assistance.
- Run the Hermes review.
- Compare findings.
- Fix verified issues and document intentional tradeoffs.

Suggested commands:

```powershell
hp review-diff
hp pr-ready
hp pr-description
```

### Friday: Reflect

Spend 15 minutes answering:

- What can I now explain that I could not explain Monday?
- Which assumption cost me the most time?
- Which review finding should I learn to catch myself?
- Was my estimate accurate? Why or why not?
- What is one behavior I will practice next week?

Run:

```powershell
hp weekly-notes-review
```

## An Eight-Week Starter Curriculum

Use real work whenever possible. If a week is busy, repeat the same skill rather
than rushing through the curriculum.

| Week | Focus | Evidence of progress |
| --- | --- | --- |
| 1 | Repository navigation | A one-page system map with file references |
| 2 | Task clarification | A work item with goal, non-goals, and verification |
| 3 | Small implementation plans | A plan that matches the final diff reasonably well |
| 4 | Debugging discipline | A journal showing hypotheses and falsifying checks |
| 5 | Test design | Tests mapped to behavior and risk |
| 6 | Code review | A self-review and Hermes review delta |
| 7 | Tradeoff thinking | A short comparison with a clear recommendation |
| 8 | Communication and ownership | A concise PR description and accurate handoff note |

At the end, repeat the curriculum on harder tasks. Progress comes from increasing
ambiguity and scope while keeping your reasoning clear.

## Questions That Build Better Instincts

Ask questions that expose mechanisms and tradeoffs:

- “Show me the request path and cite the files.”
- “What invariant is this code protecting?”
- “What would break if this abstraction changed?”
- “Which assumption in my plan is least supported?”
- “What is the cheapest check that would disprove this hypothesis?”
- “Why is this an integration test rather than a unit test?”
- “What behavior is currently untested?”
- “What would a reviewer need to know that the diff cannot show?”

Avoid vague prompts such as “fix this,” “make it better,” or “write all the
tests.” They optimize for output, not learning.

## Know When to Ask a Teammate

Hermes can inspect code and critique reasoning. A teammate is the right source
when you need:

- Product intent or priority.
- Team-specific conventions that are not documented.
- Historical context behind a surprising design.
- Permission to expand scope.
- Production access or sensitive operational context.
- Ownership decisions across teams.

Bring evidence and a focused question:

```text
I traced the behavior through <files>. I expected <behavior>, but observed
<result>. I tested <checks>, which ruled out <hypotheses>. Is <specific
assumption> correct, or is there context I am missing?
```

That demonstrates independence without hiding uncertainty.

## Track Evidence, Not Hours

Once a week, record:

- One system you can now explain.
- One bug you isolated with hypotheses.
- One test decision you can defend.
- One review issue you caught before Hermes.
- Estimate versus actual time.
- One question you asked earlier than you would have before.

The objective is not to use Hermes more. It is to need less help for the same
class of problem and to use help intelligently on harder problems.

## Common Failure Modes

- **Copying code you cannot explain:** stop and request a line-by-line mechanism
  explanation, then verify it in the codebase.
- **Letting Hermes define requirements:** return to the ticket or ask the human
  owner.
- **Asking for a fix before investigating:** write hypotheses and checks first.
- **Trusting file or API claims without inspection:** require citations and open
  the cited source.
- **Writing too many tests:** protect important behavior, not every internal
  branch.
- **Using polished text as proof of understanding:** explain the design aloud or
  from memory.
- **Skipping human review:** Hermes is an additional reviewer, not the accountable
  engineer.

## A Good First Session

Choose a small ticket and start Hermes in that repository:

```powershell
hermes
```

Then say:

```text
I am a junior engineer using this task to practice codebase navigation and
implementation planning. The task is: <task>.

First, ask me to explain where I think the behavior lives and how it works. Do
not give me the answer until I attempt it. Then inspect the repository, correct
my model with file-path evidence, and help me create a small plan with risks and
tests. Keep a short list of my knowledge gaps for an end-of-session quiz.
```

That single session combines prediction, repository reading, planning, and
feedback—the core of the entire upskilling system.
