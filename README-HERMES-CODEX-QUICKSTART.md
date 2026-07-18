# Hermes + Codex Quickstart

This machine has Hermes configured to use the Codex subscription path.

## Current Setup

Hermes config path:

```text
C:\Users\Owner\AppData\Local\hermes\config.yaml
```

Current model config:

```yaml
model:
  provider: openai-codex
  base_url: https://chatgpt.com/backend-api/codex
  openai_runtime: codex_app_server
  model: gpt-5.3-codex
```

Codex config path:

```text
C:\Users\Owner\.codex\config.toml
```

Hermes registered an MCP callback named `hermes-tools` in Codex config so Codex runtime turns can access Hermes-provided tools.

## Start Hermes

Open a new PowerShell terminal and run:

```powershell
hermes
```

One-shot mode:

```powershell
hermes -z "Reply with exactly: HERMES_CODEX_OK"
```

## Useful Commands

Check Hermes version:

```powershell
hermes --version
```

Check Codex auth:

```powershell
hermes auth status openai-codex
```

Show Hermes config:

```powershell
hermes config show
```

Change the model:

```powershell
hermes config set model.model gpt-5.3-codex
```

Use a model only for one run:

```powershell
hermes -m gpt-5.3-codex -z "Summarize this repository."
```

## Good First Prompts

Repository orientation:

```text
Map this repo for me. Explain the main modules, commands, data flow, and where a new engineer should start.
```

Implementation planning:

```text
Help me implement <feature>. First inspect the repo and give me a scoped plan with files, risks, and tests.
```

Code review:

```text
Review my current diff. Prioritize correctness, regressions, missing tests, and maintainability.
```

Upskilling:

```text
Act as my senior SWE coach while we work on this task. Explain the engineering judgment behind each major decision.
```

Notes:

```text
Turn this session into concise engineering notes with decisions, blockers, follow-ups, and tomorrow's first step.
```

## When to Use Hermes vs Codex Directly

Use Hermes when you want:

- A broader personal assistant workflow.
- Notes, memory, organization, or project rituals.
- Multi-step planning around engineering work.
- Codex-backed coding plus Hermes-style tooling.

Use Codex directly when you want:

- Focused coding inside a repo.
- Fast patching and verification.
- Native Codex workflows without the extra Hermes layer.

The combined setup gives you both: Hermes for orchestration and Codex for strong coding runtime behavior.
