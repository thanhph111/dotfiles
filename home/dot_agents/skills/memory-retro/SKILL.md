---
name: memory-retro
description: 'On-demand memory and instruction retrospective: review recent human corrections, overruled choices, manual diff edits, verification failures, tmp/HANDOFF.md, and stale rules to propose targeted L0, L2, or L4 updates and deletions without overfitting. Use when the user asks to review, consolidate, prune, or improve agent memory, skills, or AGENTS.md after a work cycle or model upgrade.'
---

# Memory and instruction retrospective

Run an on-demand review of agent instructions, skills, and project memory after a work cycle, repeated user corrections, or a model upgrade. Inspect first and report a concise proposal. Change no files until the user approves what to apply.

## 1. Gather signal

Inspect only what exists in the active repository and personal setup:

- **Human corrections and overrides:** Check recent session turns, PR comments, and any manual review diffs where the human redirected an approach, corrected output, or overruled a design choice. In agent-first workflows where the human rarely hand-edits files, repeated conversational corrections reveal real taste and invariants more reliably than manual diffs alone.
- **Unprompted decision choices:** Check recent session turns where the agent listed non-trivial design, architecture, or taste decisions with rejected alternatives, especially choices the user challenged or revised.
- **Verification failures and ephemeral handoffs:** Check `tmp/HANDOFF.md`, session reports, and repeated test or check failures for durable traps, missing deterministic guards, or rejected options that still live outside Git.
- **Existing instructions and expiry tags:** Scan `AGENTS.md`, `CLAUDE.md`, local `SKILL.md` files, and `delete_when` fields for expired workarounds, broken commands, or rules written for older models. When running in Claude Code (`>= 2.1.283`), note `/doctor prompt-audit` as an optional built-in signal.

## 2. Filter through anti-overfitting gates

Apply every gate before recommending an addition so memory stays lean and does not cause regressions on unrelated tasks:

- **Prune before adding:** Look first for obsolete model crutches, expired `delete_when` entries, dead pointers, or prose duplicated from code that can be deleted.
- **Recurrence check:** Reject one-off task quirks. Propose a standing rule or taste preference only when the same mistake or correction recurs across independent tasks, or when it guards an irreversible boundary.
- **Executable-first check:** If a linter, type, schema, hook, or test can catch the failure deterministically, propose that L4 code check instead of adding prose.
- **Two-speed scope check:** Never promote a first-time lesson directly into always-loaded L0 (`AGENTS.md` or global agreement), where it acts on every later task. Keep new lessons narrowly scoped in L2 docs or skills with `applies_when` (including an explicit negative boundary), `verified_on`, and `delete_when`. Graduate to L0 only after cross-task recurrence confirms no drag on unrelated work.
- **Decision versus rule split:** When the real value is _why_ one concrete choice won and which alternatives were rejected, recommend a dated decision record (ADR or Scriptorium decision note) rather than encoding a context-specific choice as a global rule.

## 3. Report for approval

Present a short, scannable three-part proposal and wait for the user to choose what to apply:

1. **Retire or prune:** Rules, workarounds, or duplicated prose to delete or tighten, with the concrete evidence that makes them obsolete.
2. **Automate or promote:** Proposed L4 checks first, then scoped L2 notes (with `applies_when`, `verified_on`, `delete_when`), and L0 edits only when recurrence is proved. Include exact draft wording and the model-era or problem rationale to record in the commit body.
3. **Record as dated decision:** Any session-bound rationale or rejected alternatives worth preserving as a dated Git decision record.
