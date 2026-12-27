# AI tools

This repo manages the hand-written config for Codex (the CLI and the ChatGPT desktop app), Claude Code, and Antigravity / Gemini CLI on every machine. The preferences and the working agreement are plain files in [`home/.agent-config`](../../home/.agent-config). This page describes how chezmoi applies them. The [agent VM](./agent-vm.md) reads the same files through mise and adds its own rules. State, caches, logins, and the allow lists the apps grow on their own stay on each machine.

## What is managed

| Target                                                             | Source                                                 | How                                                                                     |
| ------------------------------------------------------------------ | ------------------------------------------------------ | --------------------------------------------------------------------------------------- |
| `~/.codex/AGENTS.md`, `~/.claude/CLAUDE.md`, `~/.gemini/GEMINI.md` | `agreement*.md` in `home/.agent-config`                | One shared working agreement, rendered once per agent with a short agent-specific tail. |
| `~/.codex/config.toml`                                             | `home/.agent-config/codex-config.toml`                 | Managed keys merged into the existing file.                                             |
| `~/.claude/settings.json`                                          | `home/.agent-config/claude-settings.json`              | Managed keys merged into the existing file.                                             |
| `~/.agents/skills/*`                                               | `home/dot_agents/skills`                               | Plain files. Codex reads this directory as its user skills.                             |
| `~/.claude/skills/*`                                               | The same files, included from `home/dot_claude/skills` | Claude Code does not read `~/.agents`, so each shared skill is rendered a second time.  |
| Claude Code plugins                                                | `enabledPlugins` in `claude-settings.json`             | Declared only. Claude Code does not install from settings; see below.                   |

Everything else under `~/.codex`, `~/.claude`, and `~/.gemini` is ignored: `auth.json`, `~/.claude.json`, `~/.gemini/config/config.json`, OAuth tokens, sessions, transcripts, plugin caches, memories, and the allow lists (`~/.codex/rules`, Codex project trust, Claude `permissions`). Claude's `permissions` and `autoMode` keys are never touched because they are machine-local and can hold work-specific text.

`~/.claude/rules`, `~/.claude/agents`, `~/.claude/skills`, and `~/.claude/keybindings.json` are allowlisted, so a new file there can be added with `chezmoi add`.

## Plugins on a new machine

`enabledPlugins` tells Claude Code which plugins should be on, but it installs nothing by itself; `claude plugin list` leaves out a declared plugin until you install it. Once per machine, install every declared plugin:

```bash
jq -r '.enabledPlugins | keys[]' ~/.claude/settings.json | xargs -n 1 claude plugin install
```

The two language server plugins only connect Claude to a program that must be there already, `pyright-langserver` and `rust-analyzer`. Codex plugins are toggled in the app; the toggles it writes to `config.toml` stay machine-local.

## MCP connections

Configure Model Context Protocol (MCP) connections in each agent on each machine. Keep their endpoints, credentials, and enabled state out of `home/.agent-config`.

- Codex stores personal connections in `~/.codex/config.toml`. A project can declare its connections in `.codex/config.toml`. See [Codex MCP configuration](https://learn.chatgpt.com/docs/extend/mcp?surface=cli).
- Claude Code stores user-wide and private project connections in `~/.claude.json`, which this repo ignores. Shared project connections belong in the project's `.mcp.json`. See [Claude Code MCP scopes](https://code.claude.com/docs/en/mcp#mcp-installation-scopes).

Use user scope for a personal connection you want across projects. Claude Code's default scope limits a connection to the current project. Plugins manage the servers they provide.

## The merge rule

Codex writes project trust, plugin toggles, marketplaces, and notices into `config.toml`. Claude Code writes `/model`, `/effort`, plugin installs, and auto mode into `settings.json`. A plain managed file would delete that state on every apply, so both files are `modify_` templates: the repo wins for the keys it declares, the app wins for everything else.

Plain meaning:

- Change a preference in `home/.agent-config` and apply; the app's own entries survive.
- Remove a key from its file and the machine keeps its current value. Delete it by hand, or add a `deleteValueAtPath` line to the template for one apply.
- Model and reasoning choices stay local to both agents, so an apply preserves choices made in the app or CLI.
- When every managed key already holds its value, the template returns the file untouched, byte for byte. The apps' own formatting and additions never show up as drift.
- Only a real difference in a managed key triggers a rewrite, for example after you edit a preference file or change the approval policy in the app. That rewrite comes out with sorted keys and no comments; both apps keep the layout they find.

Restart Codex after `config.toml` changes. Claude Code reloads its settings on its own.

## Apply safely

The two merged files are the only targets with app state in them. Before the first apply on a machine, and after a change to a preference file:

1. Quit the ChatGPT app and finish open Claude Code sessions, so nothing rewrites the files while chezmoi does.

2. Keep a copy to fall back on:

   ```bash
   cp ~/.codex/config.toml ~/.codex/config.toml.bak
   cp ~/.claude/settings.json ~/.claude/settings.json.bak
   ```

3. Review. The first `config.toml` diff is long because the file is re-serialized. Check that every `[projects."..."]`, `[plugins."..."]`, and `[marketplaces.*]` table appears on the `+` side, and that `permissions` and `autoMode` survive in `settings.json`:

   ```bash
   chezmoi diff ~/.codex/AGENTS.md ~/.claude/CLAUDE.md ~/.gemini/GEMINI.md
   chezmoi diff ~/.codex/config.toml ~/.claude/settings.json
   ```

4. Apply files only, then start Codex and Claude Code once; both fail loudly on a config they cannot read:

   ```bash
   chezmoi apply --exclude=scripts
   ```

If something is wrong, copy the `.bak` files back. A later `chezmoi status` showing `MM` on one of these files means a managed key changed on the machine, for example an approval policy switched in the app. Apply to restore the repo value, or edit the preference file to adopt the new one.

## Change a preference

Edit `claude-settings.json` or `codex-config.toml` in `home/.agent-config`, then preview and apply. Codex's approval and sandbox keys are separate, in `agents.codex.config` in `home/.chezmoidata/agents.yaml`, because Codex on the agent VM runs without either.

```bash
chezmoi diff ~/.codex/config.toml ~/.claude/settings.json
chezmoi apply
```

The working agreement lives in the `agreement*.md` files in `home/.agent-config`. Keep the rendered result under 200 lines and under 20 KB across every target (including machine tails): every agent loads it into every session, and shorter files are followed more reliably.

Vendor auto-memory is disabled in both `claude-settings.json` (`autoMemoryEnabled: false`, paired with `CLAUDE_CODE_DISABLE_AUTO_MEMORY=1` in shell and `systemd` environment files) and `codex-config.toml` (`memories = false`, `external_agent_memory_import = false`, and `[memories]`). Durable lessons belong in the owning Git repository or knowledge vault, while temporary multi-session state lives in the repo's ignored `tmp/HANDOFF.md`. `claude-settings.json` sets `cc-plugin-agents-md@builtin` to `claude-md-and-agents-md` so a repository's `CLAUDE.local.md` never hides `AGENTS.md`, and sets `includeGitInstructions: false` so Claude Code's built-in Git prompt does not compete with the agreement's commit and PR rules. `codex-config.toml` raises `project_doc_max_bytes` to `65536` and sets `[shell_environment_policy] ignore_default_excludes = false` so default secret environment variable filters apply. Documentation architecture and diagram rules live on demand in the `docs-and-diagrams` skill instead of the always-loaded agreement.

The agreement is written to outlast model releases, so it describes how you want to work and stays silent about any one model's habits. Rules that exist only to counter a model's quirk belong in settings, where a version bump can change them without touching the text: `outputStyle` for Claude Code and `model_verbosity` for Codex, both in `home/.agent-config`. Revisit the agreement when an agent keeps doing something you dislike across models, not when a vendor publishes a new prompting guide.

## Add and update shared skills

Do not also install one of these skills with `npx skills`. topgrade runs `npx skills update --global`, which overwrites the copy in `~/.agents/skills` when upstream changes.

1. Put `SKILL.md` under `home/dot_agents/skills/<name>/`.

2. When Claude Code should see it too, add `home/dot_claude/skills/<name>/SKILL.md.tmpl` containing:

   ```gotemplate
   {{ include "dot_agents/skills/<name>/SKILL.md" -}}
   ```

3. When the skill comes from an upstream repository, keep its license file and add its `name`, `repo`, `path`, and last-reviewed commit `ref` under `agents.skills.customized` in `home/.chezmoidata/agents.yaml`.

`github_cli_skills` is disabled in `home/.chezmoitemplates/topgrade.toml` because `gh skill` expects frontmatter metadata that chezmoi-managed skills omit and does not support root-`SKILL.md` repositories.

### Check for skill updates

- `dot-skills status` reports newer upstream commits for the skills under `agents.skills.customized`.
- `dot-skills diff [skill]` prints the upstream patch since the recorded `ref`. It changes nothing.

## Secrets

Logins live in `~/.codex/auth.json`, `~/.claude/.credentials.json` on Linux, and the macOS keychain. Log in once on each machine; never copy those files into the repo.

Provider credentials and authentication headers also stay local. The merge preserves these unmanaged entries in `config.toml`, and chezmoi restricts the file to its owner.
