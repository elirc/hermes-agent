# Using Hermes for Work Productivity and Daily Life

Hermes is most useful as a consistent place to turn scattered inputs into clear
next actions, preserve context, and review what is falling through the cracks.
It can help with engineering work, meetings, personal administration, errands,
learning, and weekly planning.

The aim is not to build a complicated productivity system. It is to make it easy
to answer:

- What matters today?
- What am I waiting on?
- What is the next concrete action?
- What context will I need when I resume?
- What did I promise that is still unfinished?

## The Simple Operating Loop

Use one loop for work and personal responsibilities:

```text
Capture -> Clarify -> Plan -> Execute -> Close -> Review
```

1. **Capture:** collect tasks, notes, ideas, and commitments in one inbox.
2. **Clarify:** turn each item into an outcome, next action, deadline, or deletion.
3. **Plan:** choose what matters within realistic time and energy.
4. **Execute:** work from a short list with a work-in-progress limit.
5. **Close:** record decisions, results, and the next step before switching.
6. **Review:** find stale commitments and adjust priorities each week.

Hermes can help at every stage, but your notes or task file remain the source of
truth.

## Choose a Home for Your Information

Do not scatter durable information across chat transcripts. Keep it in files you
control. The engineering pack uses:

```text
C:\Users\Owner\obsidian-vault\
  engineering\
    daily\
    debugging\
    decisions\
    meetings\
    reflections\
    reviews\
  personal\
    inbox.md
    projects.md
    waiting.md
    someday.md
    daily\
    weekly\
```

This is a suggested structure, not a requirement. Use any notes directory that
you already trust. Tell Hermes the exact location when asking it to read or write
notes, and inspect changes before relying on them.

Keep sensitive credentials, identity documents, medical details, financial
account numbers, and private third-party information out of prompts and ordinary
notes unless you have deliberately chosen a secure storage method.

## Set Up the Prompt Helper

The repository includes reusable work prompts:

```powershell
$HermesPack = "C:\path\to\hermes-agent"   # your clone of this repo
function hp($name) {
  $prompt = Join-Path $HermesPack "prompts\$name.txt"
  hermes -z (Get-Content $prompt -Raw)
}
```

Common commands:

```powershell
hp weekly-plan
hp work-item
hp task-breakdown
hp comms-update
hp resume-note
hp daily-log
hp weekly-notes-review
```

For personal routines not covered by a prompt file, start an interactive session:

```powershell
hermes
```

## Start With Three Files

You can run most of this system with only three files:

### `inbox.md`

Capture unfinished thoughts without organizing them:

```markdown
# Inbox

- Renew car registration
- Ask Priya whether the API deadline moved
- Look into failing checkout test
- Plan Mom's birthday dinner
- Course recommendation from Alex
```

### `projects.md`

Track outcomes that require more than one action:

```markdown
# Active Projects

## Checkout reliability

Outcome:
Next action:
Waiting on:
Deadline:
Notes:

## Mom's birthday dinner

Outcome:
Next action:
Waiting on:
Deadline:
Notes:
```

### `waiting.md`

Track delegated items and external dependencies:

```markdown
# Waiting For

| Item | Person or system | Requested | Follow up |
| --- | --- | --- | --- |
| API deadline confirmation | Priya | 2026-07-28 | 2026-07-30 |
```

The inbox prevents loss, projects preserve outcomes, and the waiting list keeps
other people's actions from becoming invisible.

## Morning: Build a Realistic Day

Spend 5–10 minutes giving Hermes:

- Today's calendar or fixed commitments.
- Active work and personal projects.
- Anything due soon.
- Items on the waiting list.
- Available focus time and energy.

Use:

```text
Help me plan today from the information below.

Constraints:
- Protect one focused block for the most important outcome.
- Allow time for interruptions and administrative work.
- Limit active work to two items.
- Identify one item I should explicitly defer.
- Turn every selected item into a physical next action.

Output:
1. Must complete.
2. Focus block.
3. Small administrative tasks.
4. Waiting/follow-up.
5. Personal commitment.
6. What I am not doing today.

<paste calendar, tasks, and constraints>
```

Do not accept a plan that uses every minute. A useful plan has slack.

## During Work: Turn Vague Requests Into Actions

When a message or ticket arrives, do not immediately start working. Clarify it:

```powershell
hp work-item
```

For larger work:

```powershell
hp task-breakdown
```

A good next action starts with a verb and can be completed in one session:

- “Open the checkout controller and trace validation.”
- “Draft three dinner options and text the family.”
- “Call the dentist to request two appointment windows.”

“Work on checkout,” “plan dinner,” and “handle dentist” are reminders, not
actions.

## Protect Focus

Before a focus block, ask Hermes to create a compact execution card:

```text
Create a 60-minute focus card for this outcome: <outcome>.

Include:
- The one result I should produce.
- The first command or physical action.
- At most four steps.
- The likely distraction or blocker.
- A stopping point and a resume note.

Do not add optional improvements.
```

Keep no more than two projects in progress. New requests go to the inbox unless
they truly replace a current priority.

If you become stuck, ask Hermes to help separate:

- A missing decision.
- Missing information.
- A technical problem.
- A dependency on someone else.
- Avoidance because the next action is unclear.

Each type requires a different response.

## Preserve Context Before Switching

Context switching becomes expensive when you leave no restart point. For
engineering work, run:

```powershell
hp resume-note
```

For a general task, use:

```text
Write a resume note for <task>.

Include:
- Current state.
- Decisions already made.
- Open question or blocker.
- Relevant files, links, or people.
- The literal first action when I return.
- What "done" means.

Keep it under 150 words.
```

The “first action” should be specific enough that you can resume without
reconstructing the session.

## Meetings: Prepare, Capture, and Follow Through

### Before the Meeting

Ask Hermes to turn context into a short agenda:

```text
Prepare me for a 30-minute meeting about <topic>.

Using the context below, give me:
- The desired decision or outcome.
- Three agenda items.
- Facts I should verify.
- Questions I need answered.
- Risks or disagreements to surface.
- What I should send afterward.

<paste relevant context>
```

### After the Meeting

Paste your rough notes:

```text
Clean up these meeting notes without inventing missing details.

Extract:
- Decisions and rationale.
- Action items with owner and date.
- Open questions.
- Risks.
- Items to add to my waiting list.

Flag every action that lacks an owner or date.
```

Move the resulting actions into your task source of truth. A polished meeting
summary is not useful if the commitments remain trapped inside it.

## Communication: Send Clearer Updates Faster

Run:

```powershell
hp comms-update
```

Or use this structure:

```text
Status: What changed or is now true.
Risk: What may prevent the intended result.
Next: The next action and expected timing.
Ask: What you need, from whom.
```

Always review names, dates, claims, and tone before sending. Hermes can draft a
message, but it should not autonomously send workplace or personal communication
unless you have explicitly reviewed and authorized that exact action.

## End of Work Session: Make Stopping Cheap

Before closing a repository or changing projects:

```powershell
hp resume-note
```

Capture:

- Current branch or task.
- Files changed.
- Passing and failing checks.
- Important decisions.
- The next command.
- The next implementation step.

This is one of the highest-return Hermes habits because it prevents tomorrow from
starting with an archaeology session.

## End of Day: Close Open Loops

Use:

```powershell
hp daily-log
```

Then spend five minutes on this shutdown checklist:

- Move new commitments into the inbox or projects list.
- Update anything delegated in `waiting.md`.
- Record decisions that future-you may question.
- Choose tomorrow's first action.
- Identify one item you are deliberately not carrying overnight.

A short, honest log is better than a complete diary.

## Weekly Review: Stay on Top of Things

Once a week, give Hermes your:

- Daily notes.
- Projects list.
- Waiting list.
- Calendar for the next two weeks.
- Inbox.
- Any due dates or recurring responsibilities.

Use:

```text
Run my weekly review using the notes below.

1. List completed outcomes worth recording.
2. Find commitments with no next action.
3. Find waiting items that need follow-up.
4. Flag deadlines in the next 14 days.
5. Identify stale projects and recommend: continue, defer, delegate, or drop.
6. Select the three outcomes that matter most next week.
7. Reserve time for maintenance, relationships, rest, and one enjoyable activity.
8. End with Monday's first concrete action.

Do not create new goals unless they follow from my notes.
```

For engineering notes, the existing command is:

```powershell
hp weekly-notes-review
```

The purpose of a weekly review is to renegotiate commitments while there is still
time—not to produce an impressive report.

## Monthly Review: Improve the System

Once a month, run:

```powershell
hp monthly-review
```

For broader life administration, ask:

```text
Review this month's daily and weekly notes.

Identify:
- What consumed more time than expected.
- Repeated unfinished commitments.
- Responsibilities I should automate, batch, delegate, or stop.
- Relationships or personal priorities that received too little attention.
- One workflow that helped and one that created overhead.
- Exactly three measurable adjustments for next month.
```

Remove rituals that take more effort than the problems they solve.

## Personal Life Use Cases

### Errands and Administrative Tasks

```text
Batch these errands by location, dependency, and opening hours. Identify anything
I should call or verify before leaving. Produce the shortest practical sequence,
not a full-day itinerary.

<paste errands>
```

Verify current opening hours and deadlines from authoritative sources when they
matter.

### Event or Trip Preparation

```text
Turn this event into a preparation checklist. Work backward from the date and
separate reservations, purchases, communication, packing, and day-of actions.
Show the next action and the last responsible date for each time-sensitive item.

<paste details>
```

Use current sources for travel rules, schedules, prices, or reservations.

### Household Maintenance

```text
Organize these household tasks into urgent safety issues, preventive maintenance,
quick fixes, and projects. Identify what needs a professional and what information
I should gather before requesting a quote.

<paste list>
```

Do not use Hermes as a substitute for a qualified professional on electrical,
structural, gas, medical, legal, or other high-risk decisions.

### Learning and Reading

```text
Turn this learning goal into four weekly outcomes. Each week must include one
small artifact or demonstration, not just reading time. Keep the total workload
under <hours> per week.

Goal: <goal>
```

### Difficult or Avoided Tasks

```text
Help me start this task without motivational filler: <task>.

Ask at most two questions, then give me:
- The smallest useful outcome.
- A first action under five minutes.
- A 25-minute work block.
- A clear stopping point.
- What to record if I do not finish.
```

## Optional Automation

Once the manual routines are genuinely useful, automate their reminders with
Windows Task Scheduler:

| Time | Routine | Input |
| --- | --- | --- |
| Weekdays, morning | Daily plan | Calendar, projects, waiting list |
| Weekdays, late afternoon | Shutdown log | Current sessions and task notes |
| Friday afternoon | Weekly review | Inbox, projects, waiting, daily notes |
| First workday monthly | Monthly review | Weekly reviews and project outcomes |

Automation should open or generate a draft for review. Do not automatically send
messages, make purchases, change appointments, or expose private information.

## Guardrails

- **Verify changing information.** Dates, laws, prices, schedules, product
  details, and travel information can become stale.
- **Protect private information.** Redact secrets and minimize third-party data.
- **Keep one source of truth.** Chat output should be copied into your actual
  notes or task system.
- **Review external actions.** Confirm the exact recipient, content, date, and
  consequence before sending or changing anything.
- **Do not confuse planning with progress.** Every Hermes session should end in a
  concrete action, decision, or artifact.
- **Keep the system small.** Add a ritual only when it solves a recurring problem.

## A Minimal Routine to Start Tomorrow

You do not need the full system on day one.

### Morning, 5 minutes

Paste today's commitments into Hermes and choose:

- One must-finish outcome.
- One focused block.
- Two small tasks.
- One personal commitment.

### During the day, 1 minute per switch

Write the next action before changing tasks.

### Evening, 5 minutes

- Record what finished.
- Update the waiting list.
- Capture tomorrow's first action.

### Friday, 20 minutes

- Empty the inbox.
- Review active projects.
- Follow up on waiting items.
- Choose next week's three outcomes.

After two weeks, keep only the parts that made work easier or prevented something
important from being forgotten.
