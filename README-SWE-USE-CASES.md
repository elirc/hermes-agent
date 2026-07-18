# Hermes for Software Engineers: Popular Use Cases

Hermes is most useful when you treat it as a persistent engineering partner: part pair programmer, part reviewer, part research assistant, and part project organizer.

## Daily Coding Partner

Use Hermes to break down tasks before writing code.

Example prompt:

```text
Read this repo and explain the smallest safe implementation plan for adding <feature>. Include likely files, risks, and tests.
```

Good use cases:

- Find the relevant files for a bug or feature.
- Explain unfamiliar code paths.
- Generate a focused implementation plan.
- Make small, scoped changes.
- Run tests and summarize failures.
- Compare alternative approaches before committing to one.

## Code Review Assistant

Hermes can help you review code like a senior engineer: looking for behavior changes, edge cases, regressions, missing tests, and maintainability risks.

Example prompt:

```text
Review my current git diff. Prioritize bugs, regressions, missing tests, and unclear ownership boundaries.
```

Use this before opening a PR and again after addressing review comments.

## Debugging Partner

When a bug feels messy, ask Hermes to build a failure map.

Example prompt:

```text
Help me debug this failure. First identify the system boundary, expected behavior, observed behavior, likely causes, and the fastest verification steps.
```

Good debugging uses:

- Parse stack traces.
- Trace data flow.
- Identify regression windows.
- Design quick reproduction steps.
- Add temporary logging.
- Turn a bug into a minimal failing test.

## Test Design

Hermes can help decide what deserves testing and where the test should live.

Example prompt:

```text
Given this change, suggest the smallest meaningful test coverage. Separate unit, integration, and end-to-end risks.
```

Ask it to avoid test bloat. Good tests should lock down behavior, not implementation trivia.

## Documentation and Handoff

Hermes is strong at turning scattered work into readable notes.

Example prompt:

```text
Summarize this change for a PR description. Include user impact, technical approach, risks, and verification.
```

Useful outputs:

- PR descriptions.
- Release notes.
- Architecture decision records.
- Onboarding notes.
- Incident timelines.
- Meeting summaries.

## Learning New Codebases

Use Hermes to orient you before you dive into implementation.

Example prompt:

```text
Give me a map of this repo: main modules, data flow, important commands, and where a new engineer should start.
```

Follow-up prompts:

- "What are the highest-risk files?"
- "Where are the core abstractions?"
- "What conventions does this repo seem to follow?"
- "What should I avoid changing casually?"

## Automation Ideas

Hermes can become part of repeatable engineering rituals:

- Morning repo status summary.
- PR readiness checklist.
- Test failure triage.
- Dependency upgrade review.
- Weekly learning review.
- Sprint task breakdown.
- Design-doc critique.
