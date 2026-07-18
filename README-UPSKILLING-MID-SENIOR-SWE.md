# Using Hermes to Upskill Toward Mid and Senior SWE

The fastest way to grow is not just to write more code. It is to improve how you read systems, make tradeoffs, communicate decisions, reduce risk, and help other engineers move faster. Hermes can help you practice those habits deliberately.

## Skill Ladder

Junior-to-mid growth usually means:

- You can finish scoped tasks independently.
- You understand the surrounding code before editing.
- You write tests that protect behavior.
- You ask better questions earlier.
- You communicate blockers clearly.
- You can debug without thrashing.

Mid-to-senior growth usually means:

- You reason across systems, not just files.
- You reduce ambiguity for others.
- You make tradeoffs explicit.
- You spot long-term maintenance risks.
- You mentor through clear feedback.
- You turn vague product goals into executable plans.

## Weekly Upskilling Loop

Use this loop every week.

1. Pick one project or feature area.
2. Ask Hermes to map the system.
3. Choose one small improvement or bug.
4. Implement with tests.
5. Ask Hermes for a senior-style review.
6. Write a short reflection on what you learned.

Prompt:

```text
Act as a senior SWE coach. Help me turn this task into a learning loop. Identify what concepts I should practice, what good execution looks like, and how I can verify I understood it.
```

## Practice System Reading

Senior engineers are often fast because they can build a mental model before touching code.

Prompt:

```text
Read this repo area and explain the request lifecycle, major abstractions, data ownership, and failure modes. Assume I want to become dangerous in this codebase.
```

Then ask:

```text
Quiz me on this architecture. Ask one question at a time. If I answer weakly, explain the gap and give me a better mental model.
```

## Practice Tradeoff Thinking

Before implementing, ask Hermes to force the design tradeoffs into the open.

Prompt:

```text
Give me three implementation options for this feature. Compare complexity, testability, migration risk, performance, and future maintenance.
```

This is a senior habit: the code matters, but the reasoning behind the code matters too.

## Practice Code Review Taste

Ask Hermes to review code twice: once for correctness, once for maintainability.

Prompt:

```text
Review this diff like a senior engineer. First focus only on correctness and regressions. Then focus only on readability, boundaries, and future maintenance.
```

Afterward, write your own review notes before reading Hermes' suggestions. This trains your judgment instead of outsourcing it.

## Practice Debugging Discipline

Debugging is a core leveling skill.

Prompt:

```text
Do not suggest code yet. Help me form a debugging plan: hypotheses, evidence for each, fastest checks, and what result would falsify each hypothesis.
```

Strong engineers reduce uncertainty in small steps.

## Practice Communication

Hermes can help polish engineering communication without making it sound inflated.

Prompt:

```text
Rewrite this update for a team channel. Keep it concise. Include current status, blocker or risk, next step, and whether anyone needs to act.
```

Useful templates:

```text
Status: <what changed>
Risk: <what could go wrong>
Next: <what I am doing next>
Ask: <what I need, if anything>
```

## Monthly Growth Review

At the end of each month, ask Hermes to summarize your progress from notes, PRs, and reflections.

Prompt:

```text
Review my engineering notes from this month. Identify repeated strengths, repeated gaps, and three concrete growth goals for next month.
```

Good growth goals are specific:

- "Write one integration test for each backend feature."
- "Before implementation, produce a two-option tradeoff note."
- "Lead one design review and capture decisions."

## Upskilling Anti-Patterns

Avoid using Hermes only to get answers. Use it to build your instincts.

Watch for:

- Accepting generated code you cannot explain.
- Skipping tests because the patch looks plausible.
- Asking for a solution before defining the problem.
- Letting Hermes write all communication in your voice without review.
- Measuring growth by output volume instead of better judgment.

The goal is not to become dependent on Hermes. The goal is to use Hermes as a high-frequency feedback loop until the habits become yours.
