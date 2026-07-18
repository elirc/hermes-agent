# Hermes for Organizing Engineering Work

Hermes can help you turn vague work into visible, ordered, reviewable steps. The value is not just task lists. It is better attention management.

## Project Intake

When work arrives, ask Hermes to clarify the shape of it.

Prompt:

```text
Help me turn this request into an engineering work item. Identify goal, non-goals, assumptions, dependencies, risks, milestones, and verification.
```

Output format:

```markdown
# Work Item: <Name>

## Goal

## Non-Goals

## Assumptions

## Dependencies

## Risks

## Milestones

## Verification
```

## Task Breakdown

Prompt:

```text
Break this project into tasks that can fit into small PRs. For each task, include expected files, tests, and review risk.
```

Good task breakdowns should produce PR-sized slices, not a giant checklist that hides risk.

## Personal Kanban

Use a simple board:

- Backlog
- Ready
- In Progress
- Waiting
- Review
- Done

Prompt:

```text
Organize these tasks into a personal kanban. Limit work in progress to two items. Identify the next best task and why.
```

## PR Readiness Checklist

Before opening a PR, ask:

```text
Check whether this change is PR-ready. Look for missing tests, unclear naming, risky migrations, docs gaps, and review notes I should include.
```

Checklist:

- Problem is clear.
- Scope is small enough to review.
- Tests cover meaningful behavior.
- Risky areas are called out.
- Manual verification is documented.
- Follow-up work is separated.

## Context Resume Notes

At the end of a work session:

```text
Write a resume note for this task. Include current state, files touched, decisions made, failing checks, next command to run, and next implementation step.
```

Template:

```markdown
# Resume Note: <Task>

## Current State

## Files Touched

## Decisions

## Checks

## Next Command

## Next Step
```

This is one of the best uses of Hermes. It lowers the cost of stopping and starting.

## Weekly Planning

Prompt:

```text
Help me plan this engineering week. Balance urgent work, deep work, review work, learning, and cleanup. Keep the plan realistic.
```

Suggested weekly rhythm:

- Monday: plan and clarify ambiguity.
- Tuesday to Thursday: deep implementation and review.
- Friday: cleanup, docs, notes, reflection, next-week setup.

## Risk Register

For bigger projects:

```text
Create a risk register for this project. Include risk, probability, impact, mitigation, owner, and trigger condition.
```

Template:

```markdown
# Risk Register

| Risk | Probability | Impact | Mitigation | Trigger |
| --- | --- | --- | --- | --- |
```

Senior engineers are often the people who make hidden risk visible early.
