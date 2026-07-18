# Hermes for Note Taking Workflows

Hermes is useful for turning engineering work into searchable memory: decisions, debugging trails, PR context, meeting notes, and learning reflections.

## Core Note Types

Use a few repeatable formats instead of one giant notes pile.

Recommended note types:

- Daily engineering log.
- Debugging journal.
- Architecture decision record.
- Meeting notes.
- Learning reflection.
- PR handoff.
- Incident timeline.

## Daily Engineering Log

Prompt:

```text
Help me write today's engineering log. Organize it into completed work, active context, blockers, decisions, and tomorrow's first step.
```

Template:

```markdown
# Daily Engineering Log: YYYY-MM-DD

## Completed

## Active Context

## Decisions

## Blockers

## Tomorrow's First Step
```

This helps you resume faster the next morning.

## Debugging Journal

Prompt:

```text
Turn this debugging session into a journal entry: symptom, timeline, hypotheses, checks run, root cause, fix, and prevention.
```

Template:

```markdown
# Debugging Journal: <Issue>

## Symptom

## Expected Behavior

## Observed Behavior

## Hypotheses

## Evidence

## Root Cause

## Fix

## Prevention
```

Debugging journals are excellent upskilling artifacts because they show how your reasoning improves.

## Architecture Decision Record

Prompt:

```text
Convert this design discussion into an ADR. Keep it concise and include context, decision, alternatives, consequences, and follow-up work.
```

Template:

```markdown
# ADR: <Decision>

## Context

## Decision

## Alternatives Considered

## Consequences

## Follow-Up
```

## Meeting Notes

Prompt:

```text
Clean up these meeting notes. Extract decisions, action items, owners, deadlines, open questions, and risks.
```

Template:

```markdown
# Meeting Notes: <Topic>

## Decisions

## Action Items

## Open Questions

## Risks

## Raw Notes
```

## Learning Reflection

Prompt:

```text
Help me reflect on this task. What did I learn about the codebase, engineering judgment, testing, debugging, and communication?
```

Template:

```markdown
# Learning Reflection: <Task>

## What I Shipped

## What I Learned

## What Was Hard

## What I Would Do Differently

## Follow-Up Practice
```

## Note Review Ritual

Once per week, ask Hermes:

```text
Review my notes from this week. Extract recurring themes, unresolved follow-ups, decisions I should document, and one skill I should practice next week.
```

This turns notes from storage into a feedback system.
