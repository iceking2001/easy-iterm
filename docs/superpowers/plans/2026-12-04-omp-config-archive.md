# OMP Configuration Archive Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add portable, secret-free OMP model and role configuration examples to the repository and document their user-level install paths.

**Architecture:** Copy only `~/.omp/agent/config.yml` and `models.yml` into `.omp/agent/`. Preserve role/model metadata, replace both provider endpoints with `https://api.example.invalid/...`, and replace provider API key values with environment-variable names. Add the templates and environment-variable setup to the README configuration path table.

**Tech Stack:** YAML, Markdown, Python standard library for validation.

**Spec:** `docs/superpowers/specs/2026-12-04-omp-config-archive-design.md`

## Global Constraints

- Do not modify `~/.omp/agent/config.yml` or `~/.omp/agent/models.yml`.
- Do not copy databases, sessions, caches, logs, lock files, API keys, company hostnames, or absolute machine paths.
- Save templates at `.omp/agent/config.yml` and `.omp/agent/models.yml`.
- Use `RDSEC_API_KEY` and `RDSEC_TYPESAFE_API_KEY` as the `apiKey` environment-variable names.
- Use placeholder endpoints under `https://api.example.invalid/`; user selected placeholder endpoints.
- Document user-level install targets as `~/.omp/agent/config.yml` and `~/.omp/agent/models.yml`; do not instruct automatic overwrite.

## Review Focus

- A real API key or internal endpoint must not leak into either committed template; inspect endpoint and credential fields without printing their values.
- `apiKey` values must be environment-variable names, not literal credentials; verify both expected names are present.
- Model IDs, role assignments, and provider compatibility metadata must survive copying; compare source and template structures while ignoring the intentionally replaced endpoints and keys.
- README install steps must make clear that the files are per-user OMP configuration and that existing files should be backed up or merged before replacement.
- Unrelated OMP runtime data must not be copied; verify the only new OMP paths are the two YAML templates.

---

### Task 1: Add OMP templates and install documentation

**Files:**
- Create: `.omp/agent/config.yml`
- Create: `.omp/agent/models.yml`
- Modify: `README.md` configuration-file location table and OMP setup note

**Interfaces:**
- Source configuration: `~/.omp/agent/config.yml` and `~/.omp/agent/models.yml`.
- Destination templates: `.omp/agent/config.yml` and `.omp/agent/models.yml`.
- Provider credentials: `RDSEC_API_KEY` for `rdsec`, `RDSEC_TYPESAFE_API_KEY` for `rdsec-3rd`.

- [ ] **Step 1: Add `.omp/agent/config.yml`**

Copy the current non-secret role assignments and preferences from the source config without changing values. Do not copy lock files or runtime state.

- [ ] **Step 2: Add `.omp/agent/models.yml`**

Copy the current provider and model definitions. Replace the `rdsec` and `rdsec-3rd` `baseUrl` values with placeholder hosts under `https://api.example.invalid/`. Set their `apiKey` fields to `RDSEC_API_KEY` and `RDSEC_TYPESAFE_API_KEY` respectively. Keep model metadata and compatibility fields unchanged.

- [ ] **Step 3: Document installation in `README.md`**

Add both repository templates to the configuration location table with their user-level targets. Explain that users should back up or merge existing files, set the two environment variables in `~/.omp/agent/.env` (or the invoking environment), and replace placeholder endpoints locally before use. State that real credentials must never be committed.

- [ ] **Step 4: Validate YAML and redaction**

Run a small Python validation using the available YAML parser (or Ruby Psych if PyYAML is unavailable) on both templates. Assert the expected environment-variable references and placeholder hosts; assert that no source API key, actual internal hostname, or `/Users/` path is present. Compare provider IDs, model IDs, role mappings, and model metadata against source configuration while allowing only the documented endpoint/key substitutions.

Expected: both files parse; redaction assertions pass; model and role structure is retained; README names the exact source and destination paths.
