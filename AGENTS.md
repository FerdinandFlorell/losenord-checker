# AGENTS.md

## Purpose

This file is a project map for AI coding agents working in this repository. It defines how agents should work, which coding standards to follow, and which guardrails/limitations apply.

## Project Map

- `password-checker.sh` — Main Bash script. Prompts for a password (hidden input), checks it against the local `rockyou.txt` wordlist, then checks it against the Have I Been Pwned (HIBP) Pwned Passwords range API using k-anonymity.
- `README.md` — User-facing documentation: purpose, script logic, requirements, installation/usage, flags/options, and example run.
- `VISION.md` — Long-term vision, target goal, problem area, and future development direction.
- `AGENTS.md` — This file: agent instructions, coding standards, and guardrails.

## Working Rules for AI Agents

- Keep changes small, focused, and relevant to the user request.
- Do not touch unrelated files.
- Read existing files before editing to preserve current project conventions.
- Prefer simple, readable solutions over large refactors.
- Do not rename files, commands, or documented behavior without an explicit request.
- If a change affects script behavior, update `README.md` (and `VISION.md` only when the long-term direction/goal is actually affected).
- If instructions are unclear or a change is risky/destructive, ask before proceeding.

## Coding Standards

- Language/shell: Bash script (`#!/bin/bash` as currently used). Keep style consistent with the existing script.
- Use clear, descriptive variable names in uppercase for script-level constants/inputs where consistent (e.g., `ROCKYOU_PATH`, `PASSWORD`).
- Quote variable expansions (e.g., `"$PASSWORD"`, `"$ROCKYOU_PATH"`).
- Do not use `eval`, backticks for command substitution, or unsafe command construction.
- Prefer portable, common Linux tools already used by the project (`bash`, `curl`, `sha1sum`, `grep`, `awk`, `cut`, `tr`).
- Handle missing input and common failure cases with clear user-facing messages and appropriate exit codes.
- Keep output human-readable and terminal-only.
- Preserve the privacy model: the full password must never be printed, logged, saved, or sent remotely.

## Security and Privacy Guardrails

- Never hardcode secrets, tokens, credentials, or personal data.
- Never write passwords, password hashes, API responses, or check results to files, logs, temp files, or external services.
- Never print the password or full SHA-1 hash to the terminal.
- Keep the HIBP check k-anonymous: only send the first 5 characters of the SHA-1 hash to the HIBP range API.
- Do not send the full password or full hash to any network service.
- Do not add telemetry, analytics, or remote storage.
- Validate/sanitize user input where applicable; treat all input as untrusted.
- Do not add `sudo`/root requirements to the script itself; privileged commands may only be documented when necessary (e.g., extracting system wordlists).
- Only use trusted, explicit endpoints; keep external network calls minimal and handle failures safely.
- Do not introduce dependencies or tools unless explicitly requested.

## Required Checks

Run relevant checks before considering a change done:

```bash
bash -n password-checker.sh          # syntax check
shellcheck password-checker.sh       # lint/static analysis (if installed)
./password-checker.sh                # manual run: verify prompts, output, and no files created
```

For documentation-only changes, verify Markdown renders clearly and commands/filenames match the actual project files.

## AI Attribution

- Commits and pull requests created by or with the help of AI must be marked with `Assisted by: OpenCode (<actual model name>)` in the commit message and labeled `ai-assisted` on the pull request.
- Use the actual model name (never a placeholder). Example: `Assisted by: OpenCode (Big Pickle)`.

## Disclaimer

This document was written with the assistance of an AI agent.
