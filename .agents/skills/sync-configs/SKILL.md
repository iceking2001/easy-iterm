---
name: sync-configs
description: Use when comparing local machine configuration with this repository's archived templates, syncing local config changes into the repo, reviewing config drift, or preparing these configs for migration to another machine.
---

# Sync Local Configs to Repository

## Purpose

Use the README `配置文件安装位置` table as the sole manifest for comparing local configuration with repository archives. The direction is always **local machine → repository archive**. Repository templates do not overwrite local configuration through this skill.

## Workflow

1. Read the README manifest. Use only rows that identify a local source and a repository archive target. Do not recursively search for more configs, invent mappings, or infer that similarly named files should be synchronized.
2. For each manifest row, identify the exact local source and repo target. If either path is ambiguous, missing, or not actually a local-to-repo mapping (for example, an in-repository project config), report it and skip it.
3. Read source and target without printing secrets. Compare structure and values. Preserve target-only edits; do not overwrite them silently.
4. Classify each candidate before constructing a diff:
   - **Safe as-is:** reusable values only; no credentials, internal hosts/endpoints, account identifiers, personal email, machine-specific absolute paths, or unexplained target edits. Show its diff and sync it without a confirmation prompt.
   - **Sanitizable:** sensitive/local-only values can be replaced with a documented environment-variable reference, generic placeholder, or portable path without guessing an operational value. Make the replacement, show the redacted diff, report the sensitive categories and replacement forms (never originals), then sync and validate without pausing for approval.
   - **Blocked:** the value is sensitive or local-only and cannot be safely transformed without inventing a value or changing semantics, or the target has unexplained user edits that cannot be cleanly preserved. Leave that file unchanged, show only a redacted summary, and ask for the missing safe replacement or scope decision.
5. Finish inspecting every README mapping before reporting. Present one concise summary of all safe-as-is and sanitizable changes already applied and validated, plus all blocked files and the exact decision/input needed. Do not ask for approval of changes already authorized by the user's request to sync; ask only when blocked on information or an ambiguous target decision.
6. For sanitizable files, preserve structure and operational intent. Prefer `${ENV_VAR}` references for credentials and account-specific identifiers; use `https://api.example.invalid/...` only where the endpoint is a template placeholder and the user can fill the local value. For personal home paths, use `$HOME`/`${HOME}` only when the path's role is clear. If replacing a value would guess provider-specific behavior, block instead.
7. Never display original sensitive values in diffs, tool output, shell history, logs, or reports. Build sanitized candidates in memory; verify leakage with boolean/inclusion checks without printing matches. If redaction cannot be verified, do not write the candidate.
8. Update only the exact targets in the README manifest. Never modify local source files, the README manifest, or unrelated paths unless separately requested.
9. Validate each updated target's syntax, expected structure, and absence of source secrets/internal/local-only values. If validation fails, stop and report; do not continue with later files or perform an unapproved rollback.

## Hard Boundaries

- Never copy an entire live local config verbatim into the repository merely because its path is listed.
- Never write, print, log, or pass real credentials in a tool command or diff. Compare potential secret values in memory/boolean checks only.
- Never synchronize files outside explicit README mappings. In particular, do not discover or archive caches, databases, sessions, logs, shell history, SSH private keys/config, or generated runtime state.
- Never invent secret values, account-specific identifiers, internal endpoints, or credentials. If safe substitution is unclear, block that file and ask a targeted question.
- Never update the README manifest automatically to make a discovered file eligible.
- If the README row points only to a repository project config and has no separate local source, it is not a sync mapping.

## Report

For each file, report one of: `unchanged`, `updated and validated`, `blocked`, or `skipped`. For updated files, name the target, summarize safe changes, list sensitive categories and replacement forms without originals, and state validation results. For blocked files, state what input or decision is missing without exposing source values.

