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
3. Read source and target without printing secrets. Compare structure and values. Preserve user edits already present in the target by including them in the diff; do not overwrite around them silently.
4. Build a sanitized candidate. Keep reusable settings and structure; replace or omit credentials, tokens, passwords, account identifiers, internal hostnames/endpoints, personal email addresses, and machine-specific absolute paths. Use documented environment-variable names or safe placeholders where they preserve the template's purpose.
5. If any value cannot be confidently classified as safe to archive, do not include or echo it. Mark it `[REDACTED]` in the preview and ask the user to supply a safe replacement if the config needs one.
6. Present one file at a time: source path, repo target, sanitized diff, redactions/omissions, and validation to run. Ask for explicit confirmation for that file. A general request to “sync configs” authorizes inspection and previews only; it is not approval to write. Never batch-confirm several files.
7. After confirmation, update only that target. Never modify the local source, README manifest, unrelated files, or another target unless separately requested and confirmed.
8. Validate the updated target's syntax, expected structure, and absence of sensitive/local-only values. If validation fails, stop and report; do not continue to the next file or perform an unapproved rollback.
9. Continue with the next manifest entry only after reporting the current file's result. If the user declines, leave it unchanged and continue only if they still want other entries reviewed.

## Hard Boundaries

- Never copy an entire live local config verbatim into the repository merely because its path is listed.
- Never write, print, log, or pass real credentials in a tool command or diff. Compare potential secret values in memory/boolean checks only.
- Never synchronize files outside explicit README mappings. In particular, do not discover or archive caches, databases, sessions, logs, shell history, SSH private keys/config, or generated runtime state.
- Never treat urgency or broad sync authorization as per-file approval.
- Never update the README manifest automatically to make a discovered file eligible.
- If the README row points only to a repository project config and has no separate local source, it is not a sync mapping.

## Report

For each file, report one of: `unchanged`, `previewed—awaiting confirmation`, `updated and validated`, `skipped`, or `blocked`. State redactions without revealing original values. Include the exact target path and validation result after an approved write.
