---
name: docs-and-diagrams
description: 'Documentation architecture, L0-L4 portable memory governance, workaround provenance tags, issue-tracker vs roadmap split, and Mermaid or SVG diagram rules. Load when writing, restructuring, or reviewing repository documentation, ADRs, roadmaps, or diagrams.'
---

# Documentation architecture and diagrams

Apply these rules whenever creating, restructuring, or reviewing documentation, knowledge-base notes, or diagrams.

## Four documentation concerns

Separate pace, domain, authority, and verification instead of treating all prose as one habit:

- **Authority:** Executable artifacts (code, types, schemas, lockfiles, tests) own what runs today. Hand-written prose owns only what code cannot express: external ground truth, negative invariants, domain boundaries, decisions with rejected options, and coarse orientation maps that survive routine edits.
- **No copied live state:** Never copy module trees, dependency versions, flag tables, counts, or neighboring domain internals into prose. Back drift-prone rules with deletion, generation, a deterministic check, or coarse abstraction.
- **Whole-document revision:** When new understanding changes a document's structure or direction, reshape sections and retire stale claims as one coherent whole instead of appending dated updates onto older text. Keep surgical edits for small factual fixes.
- **Current behavior:** Keep READMEs and code comments describing current behavior. Drop historical comparisons once parity fixes land.

## Load modes, history lifecycle, and provenance

Match each document to how agents load it and how long it lives:

- **L0 always-loaded files (`AGENTS.md`, `CLAUDE.md`):** Keep ruthlessly short and limited to non-deducible commands, safety gates, hard invariants, and pointers. Include zero repository overviews.
- **L2 pull-loaded workarounds and traps:** Tag non-obvious workarounds or operational traps that cannot yet be enforced in code with three provenance fields so future sessions reassess before applying:
  - `applies_when`: concrete trigger plus an explicit negative boundary stating when the note does not apply.
  - `verified_on`: date and verifying command, test, or commit.
  - `delete_when`: upstream fix, dependency upgrade, or architecture change that retires the note.
- **Two-speed promotion and model-era rationale:** Avoid overfitting always-loaded rules to a single incident. Turn a verifiable failure into a code, schema, or CI check (L4) first. Otherwise keep a first-time lesson narrowly scoped in L2 with explicit applicability boundaries. Promote a rule into always-loaded L0 only after the same pattern recurs across independent tasks without overconstraining unrelated work. When adding a workaround for a model or harness quirk rather than a permanent domain invariant, record the trigger and model era in the commit body (or `delete_when`) so future model upgrades know what to delete.
- **Four kinds of history:** Keep shipped changelogs in Git commit bodies and squash-merge PRs, binding rationale in dated architecture decision records (ADRs), empirical measurements and dead ends in write-once dated evidence, and active multi-stage direction in forward-only roadmaps (`docs/roadmap.md`, `docs/plan/`) by deleting shipped items immediately.
- **Session artifacts are not the system of record:** Harness artifacts (plans, scratch reports, and chat transcripts) stay vendor-local and vanish across tools or machines. When a session produces a major decision, tradeoff debate, rejected options, or dated external evidence that future sessions depend on, promote a concise dated decision record into Git (`Scriptorium` for personal or strategic decisions, repository `docs/adr/` for technical ones) alongside any extracted rules or checklists.
- **Issue tracker versus tracked roadmap:** Put discrete, independently closable items (bugs, audit findings, small features, shared-contract RFCs, Renovate dashboards, automated outer-loop handoffs) in GitHub Issues rather than Markdown roadmaps. Keep a tracked backlog folder (`work/backlog/`) only in local-only repositories with no remote issue tracker.
- **Earn your upkeep:** Add repository documentation structure and automated doc checks only when real drift proves they earn their maintenance cost.

## Diagrams and visual maps

Choose diagram format by topology, and draw a diagram only when it communicates faster than prose:

- **Sequence first:** Ground architecture flows in a verified message-by-message sequence before drawing or describing them.
- **Redesign sketches:** Extract the core claim from reference sketches and build a clean aligned grid composition with one meaning per color rather than tracing the original layout.
- **Mermaid:** Use Mermaid for linear flows, short vertical loops, or small 2–3 branch trees (at most 8 nodes, 10 edges, and no cross-subgraph webs). Keep flowcharts legible across light and dark themes: default to `flowchart TB` (reserve `LR` for at most three short single-line nodes), use compact linear routing, replace long or multi-line `{...}` diamonds with rounded gate nodes, and pair every light fill with explicit dark text (`color:#111827`) and a neutral mid-gray edge stroke (`#6b7280`).
- **Conceptual bespoke SVG:** Use a bespoke SVG for multi-lane or cross-boundary maps: opaque light card sized for phone legibility, sparse horizontal labels, one owner per diagram, one semantic palette per set, and zero hostnames, OS versions, concrete repository rosters, or live status colors.
- **Markdown tables:** Use Markdown tables for inventories owned by code or manifests.

## Cross-repository links and locators

Keep links clickable across GitHub, mobile, headless workstations, and local editors without embedding machine folder layouts (`~/Documents/Projects/...`, `/Users/...`, or multi-level `../` paths escaping the repository root):

- **Same repository:** Use relative Markdown links (`docs/operations.md#section`).
- **Another hosted repository (GitHub or Bitbucket):** Use real HTTPS Markdown links (`https://github.com/<owner>/<repo>/blob/main/<path>#<anchor>`, pinning `<sha>` when a citation must outlive refactors). Public or future-public repositories keep references to private stores as plain logical names rather than leaking private internal paths.
- **Local-only repository with no remote:** Use inline code `` `repo:<owner>/<name>[/<path>]` ``.
- **OneDrive Personal:** Use inline code `` `od:<relPath>` ``.
