# Dotfiles

Machine setup managed with `chezmoi` across macOS, Linux, and Windows. No machine uses it today. [README.md](README.md) says what it is kept for.

Entry points: [README.md](README.md), [docs/model.md](docs/model.md) (facts vs features), [docs/guides/ai-tools.md](docs/guides/ai-tools.md), and [docs/guides/checks.md](docs/guides/checks.md).

## Commands

- `mise run setup`: sync Python tooling and install `prek` hooks.
- `mise run lint`: run all `prek` hooks across the repository.
- `mise run apply`: apply regular files (`chezmoi apply --exclude=scripts`).
- Preview regular files with `chezmoi diff`, or include scripts with `chezmoi diff --exclude=none --no-pager`. Inspect resolved data with `chezmoi execute-template '{{ includeTemplate "resolved-machine.json" . }}' | jq -S .` (or `resolved-features.json`).

## Design invariants

- **Facts vs features:** Keep machine identity (`facts`) separate from managed behavior (`features`). Scripts and templates read only `resolved-machine.json` and `resolved-features.json`, never raw machine or profile catalogs.
- **Keep it simple and portable:** Default to applying user-level tool config on every OS without per-machine feature flags or extra install machinery. Classify candidate files as config, state, cache, or secret, and track hand-written config only. Lead design proposals with a concrete recommendation and a per-file verdict table, asking only questions that change the design (such as secret handling or machine-local allow lists).
- **Public repository:** Never commit secrets, logins, auth headers, private endpoints, or work-identifying text.
- **Editing the shared working agreement (`home/.agent-config/agreement*.md`):** Keep the rendered agreement under 200 lines and under 20 KB across every target (including machine tails), model-agnostic, and long-term (put model-specific quirks in settings levers such as `outputStyle` for Claude Code or `model_verbosity` for Codex, not in the agreement). Phrase rules positively with the substitute behavior and a short reason, keeping firm wording for figurative prose. Add a rule only when requested, never stack a gating rule to patch another rule, and verify prior statements before writing "I want" or "I am" claims on the user's behalf. When changing the agreement, show the full updated text in the final reply.

## Chezmoi and formatting traps

- **Never add `.tmpl` to a `modify_` template** (`applies_when`: creating or renaming `modify_*` files such as `modify_private_config.toml` or `modify_private_settings.json`, `verified_on`: 2026-12-27, `delete_when`: chezmoi changes `modify_` template suffix semantics). Adding `.tmpl` causes chezmoi to execute the rendered output as a script instead of writing it as a file.
- **Allowlist parent directories in `home/.chezmoiignore`** (`applies_when`: managing a new top-level dot directory under `home/`, `verified_on`: 2026-12-27, `delete_when`: `home/.chezmoiignore` stops using a leading `*` allowlist). Because `.chezmoiignore` ignores `*` first, file-level negations (`!.codex/config.toml`) do nothing unless the parent directory (`!.codex`) is also un-ignored.
- **Keep `modify_` templates excluded in `dprint.jsonc`** (`applies_when`: editing `dprint.jsonc` or adding new `modify_*` templates, `verified_on`: 2026-12-27, `delete_when`: dprint supports Go template syntax inside TOML and JSON). `dprint.jsonc` excludes `home/**/modify_*` because dprint parses those files as raw TOML or JSON and fails on template directives.
- **Separate Go template directives from Markdown lists and use `text` fences for table examples** (`applies_when`: editing `.md.tmpl` files or Markdown examples in `home/.agent-config/agreement*.md`, `verified_on`: 2026-12-27, `delete_when`: dprint stops reformatting Markdown table separators or folding directives). Leave a blank line before template directives in Markdown templates so dprint does not fold them into the preceding list item, and tag Markdown table examples as `text` fences so dprint does not pad the separator row.
- **Preserve byte-for-byte identity on unchanged merges** (`applies_when`: editing `modify_private_config.toml` or `modify_private_settings.json`, `verified_on`: 2026-12-27, `delete_when`: Codex and Claude Code stop reformatting unmanaged keys). Return `.chezmoi.stdin` verbatim when `toJson` of the current and merged maps match so app reformatting never shows as permanent drift.
- **Match app file permissions on managed config** (`applies_when`: managing editor or agent settings files like Zed `settings.json`, `verified_on`: 2026-12-27, `delete_when`: apps stop enforcing `0600` on their config files). Use the `private_` prefix for files that applications rewrite with mode `0600` to avoid permission drift.
- **Do not duplicate chezmoi-managed skills with `npx skills`** (`applies_when`: adding skills under `home/dot_agents/skills/`, `verified_on`: 2026-12-27, `delete_when`: `topgrade` no longer runs `npx skills update --global`). Installing the same skill with `npx skills` causes `topgrade` to overwrite the chezmoi-managed file on upstream updates.
