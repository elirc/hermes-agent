# Getting Started with Hermes

This repository is an operating pack for using Hermes as a software engineering
assistant. Hermes handles planning, coaching, notes, and repeatable engineering
rituals while using Codex as its coding runtime.

## Prerequisites

This machine is already configured with:

- Hermes using the `openai-codex` provider.
- Codex authentication through the ChatGPT subscription path.
- A `hermes-tools` callback in the Codex configuration.

The relevant configuration files (`hermes config path` prints the first) are:

```text
C:\Users\Owner\AppData\Local\hermes\config.yaml
C:\Users\Owner\.codex\config.toml
```

Do not commit credentials or copy secrets from either file into this repository.

## 1. Verify the Setup

Open a new PowerShell terminal and run:

```powershell
hermes --version
hermes auth status openai-codex
hermes -z "Reply with exactly: HERMES_CODEX_OK"
```

The final command should print `HERMES_CODEX_OK`. If authentication is missing,
complete the Hermes Codex login flow and run the checks again.

## 2. Start Hermes

Start an interactive session:

```powershell
hermes
```

Or run a single task without entering an interactive session:

```powershell
hermes -z "Map this repository and tell me where a new engineer should start."
```

Run Hermes from the repository you want it to inspect so it has the right project
context.

## 3. Try a Repository Workflow

A useful first session is:

```text
Read this repository before proposing changes. Explain its entry points, major
modules, data flow, important commands, and the three files I should read first.
Cite the relevant file paths and label any inference.
```

For implementation work:

```text
Inspect the relevant code and give me the smallest safe implementation plan for
<feature>. Include files, non-goals, risks, and meaningful tests. Do not edit
anything until I have reviewed the plan.
```

For review:

```text
Review my current git diff. First check correctness and regressions, then check
maintainability and test quality. Cite every finding with a file and line.
```

## 4. Use the Prompt Library

Reusable prompts live in [`prompts/`](prompts/). For example:

```powershell
hermes -z (Get-Content .\prompts\map-system.txt -Raw)
hermes -z (Get-Content .\prompts\impl-plan.txt -Raw)
hermes -z (Get-Content .\prompts\review-diff.txt -Raw)
```

Add a small helper to your PowerShell profile if you use them often:

```powershell
$HermesPack = "C:\path\to\hermes-agent"   # your clone of this repo
function hp($name) {
  $prompt = Join-Path $HermesPack "prompts\$name.txt"
  hermes -z (Get-Content $prompt -Raw)
}
```

Then run prompts by name:

```powershell
hp map-system
hp test-design
hp resume-note
```

Some prompts contain placeholders such as `<feature or task>`. Edit the prompt,
provide that context in the session, or let Hermes ask for the missing detail.

## 5. Adopt One Workflow

Start with one small loop instead of installing every ritual at once:

1. Run `hp impl-plan` before making a change.
2. Write your own review notes before running `hp review-diff`.
3. End the session with `hp resume-note`.
4. Use `hp daily-log` when the work should be captured in your notes.

The central learning rule in this pack is: form your own prediction first, then
compare it with Hermes. This turns the agent's output into feedback instead of a
substitute for engineering judgment.

## Documentation

- [`README-JUNIOR-SWE-UPSKILLING.md`](README-JUNIOR-SWE-UPSKILLING.md) —
  detailed, hands-on learning loops for junior software engineers.
- [`README-PRODUCTIVITY-DAILY-LIFE.md`](README-PRODUCTIVITY-DAILY-LIFE.md) —
  routines for work productivity, personal administration, and staying on top
  of commitments.
- [`FABLEDOCS.md`](FABLEDOCS.md) — proposed consolidated rewrite of the
  READMEs (weekly loop, automation, note structure). The original READMEs were
  kept; read its status note first.
- [`FABLEPROMPTS.md`](FABLEPROMPTS.md) — source and rationale for the executable
  prompt library.
- [`README-HERMES-CODEX-QUICKSTART.md`](README-HERMES-CODEX-QUICKSTART.md) —
  detailed setup and command reference.
- [`README-SWE-USE-CASES.md`](README-SWE-USE-CASES.md) — day-to-day engineering
  use cases.
- [`README-UPSKILLING-MID-SENIOR-SWE.md`](README-UPSKILLING-MID-SENIOR-SWE.md) —
  deliberate practice and growth loops.
- [`README-NOTE-TAKING-WORKFLOWS.md`](README-NOTE-TAKING-WORKFLOWS.md) — note
  formats and review rituals.
- [`README-ORGANIZING-ENGINEERING-WORK.md`](README-ORGANIZING-ENGINEERING-WORK.md)
  — task breakdown, planning, and handoff practices.
- [`TODO.md`](TODO.md) — personal checklist for working through this pack.

## Hermes or Codex?

Use Hermes for persistent workflows: planning, coaching, notes, memory, and
multi-step engineering rituals. Use Codex directly for focused in-repository
implementation and verification when the extra workflow layer is unnecessary.
