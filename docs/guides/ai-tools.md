# AI tools

This repo manages the hand-written config for Codex (the CLI and the ChatGPT desktop app), Claude Code, and Antigravity / Gemini CLI on every machine. State, caches, logins, and the allow lists the apps grow on their own stay on each machine.

## What is managed

| Target                                                             | Source                                                         | How                                                                                     |
| ------------------------------------------------------------------ | -------------------------------------------------------------- | --------------------------------------------------------------------------------------- |
| `~/.codex/AGENTS.md`, `~/.claude/CLAUDE.md`, `~/.gemini/GEMINI.md` | `home/.chezmoitemplates/agent-constitution.md`                 | One shared working agreement, rendered once per agent with a short agent-specific tail. |
| `~/.codex/config.toml`                                             | `agents.codex.config` in `home/.chezmoidata/agents.yaml`       | Managed keys merged into the existing file.                                             |
| `~/.claude/settings.json`                                          | `agents.claude.settings` in the same file                      | Managed keys merged into the existing file.                                             |
| `~/.agents/skills/*`                                               | `home/dot_agents/skills`                                       | Plain files. Codex reads this directory as its user skills.                             |
| `~/.claude/skills/*`                                               | The same files, included from `home/dot_claude/skills`         | Claude Code does not read `~/.agents`, so each shared skill is rendered a second time.  |
| Claude Code plugins                                                | `enabledPlugins` and `extraKnownMarketplaces` in `agents.yaml` | Declared only. Claude Code does not install from settings; see below.                   |

Everything else under `~/.codex`, `~/.claude`, and `~/.gemini` is ignored: `auth.json`, `~/.claude.json`, `~/.gemini/config/config.json`, OAuth tokens, sessions, transcripts, plugin caches, memories, and the allow lists (`~/.codex/rules`, Codex project trust, Claude `permissions`). Claude's `permissions` and `autoMode` keys are never touched because they are machine-local and can hold work-specific text.

`~/.claude/rules`, `~/.claude/agents`, `~/.claude/skills`, and `~/.claude/keybindings.json` are allowlisted, so a new file there can be added with `chezmoi add`.

## Plugins on a new machine

`enabledPlugins` tells Claude Code which plugins should be on, but it installs nothing by itself; it reports a declared plugin as not installed until you install it. Once per machine, after the first login:

```bash
claude plugin marketplace add openai/codex-plugin-cc
claude plugin install commit-commands@claude-plugins-official
claude plugin install codex@openai-codex
```

Repeat the install line for each plugin listed in `agents.yaml`. Codex plugins are toggled in the app; the toggles it writes to `config.toml` stay machine-local.

## MCP connections

Configure Model Context Protocol (MCP) connections in each agent on each machine. Keep their endpoints, credentials, and enabled state out of `agents.yaml`.

- Codex stores personal connections in `~/.codex/config.toml`. A project can declare its connections in `.codex/config.toml`. See [Codex MCP configuration](https://developers.openai.com/codex/mcp).
- Claude Code stores user-wide and private project connections in `~/.claude.json`, which this repo ignores. Shared project connections belong in the project's `.mcp.json`. See [Claude Code MCP scopes](https://code.claude.com/docs/en/mcp#mcp-installation-scopes).

Use user scope for a personal connection you want across projects. Claude Code's default scope limits a connection to the current project. Plugins manage the servers they provide.

## The merge rule

Codex writes project trust, plugin toggles, marketplaces, and notices into `config.toml`. Claude Code writes `/model`, `/effort`, plugin installs, and auto mode into `settings.json`. A plain managed file would delete that state on every apply, so both files are `modify_` templates: the repo wins for the keys in `agents.yaml`, the app wins for everything else.

Plain meaning:

- Change a preference in `agents.yaml` and apply; the app's own entries survive.
- Remove a key from `agents.yaml` and the machine keeps its current value. Delete it by hand, or add a `deleteValueAtPath` line to the template for one apply.
- Model and reasoning choices stay local to both agents, so an apply preserves choices made in the app or CLI.
- When every managed key already holds its value, the template returns the file untouched, byte for byte. The apps' own formatting and additions never show up as drift.
- Only a real difference in a managed key triggers a rewrite, for example after you edit `agents.yaml` or change the approval policy in the app. That rewrite comes out with sorted keys and no comments; both apps keep the layout they find.

Restart Codex after `config.toml` changes. Claude Code reloads its settings on its own.

## Apply safely

The two merged files are the only targets with app state in them. Before the first apply on a machine, and after a change to `agents.yaml`:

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

If something is wrong, copy the `.bak` files back. A later `chezmoi status` showing `MM` on one of these files means a managed key changed on the machine, for example an approval policy switched in the app. Apply to restore the repo value, or edit `agents.yaml` to adopt the new one.

## Codex provider

`agents.yaml` declares the `codex-lb` provider but does not select it. Each machine chooses with a switch at the top of `~/.codex/config.toml`: a `model_provider` line and an `experimental_realtime_ws_base_url` line, commented out by default.

- Uncomment both lines to route the machine through codex-lb, including Codex's realtime websocket.
- Comment them out again to use the built-in OpenAI provider and the account Codex is logged in with.
- Restart Codex after a change. For the desktop app, quit it fully, not just its window.

An apply keeps whichever state the lines are in. A file without the switch at the top gets it on the next apply, which rewrites the file once as described in the merge rule. A new machine therefore starts on its own account.

The provider's base URL comes from the machine's resolved features:

```yaml
features:
  linux:
    apps:
      codex:
        provider_base_url: https://codex-lb.thanhph111.com/backend-api/codex
```

Rev-9 hosts the balancer in Docker and points at `http://127.0.0.1:2455/backend-api/codex` in `machines.yaml`. Other machines reach the public URL through Cloudflare Access, which lets WARP-enrolled devices through without a service token. A machine that still needs the token can add `http_headers` under `[model_providers.codex-lb]` by hand; the merge keeps it.

Service configuration and operation belong to [Codex LB in homelab-apps](https://github.com/thanhph111/homelab-apps/blob/main/apps/codex-lb/README.md).

## Change a preference

Edit `home/.chezmoidata/agents.yaml`, then preview and apply:

```bash
chezmoi diff ~/.codex/config.toml ~/.claude/settings.json
chezmoi apply
```

The working agreement lives in `home/.chezmoitemplates/agent-constitution.md`. Keep it under 200 lines: every agent loads it into every session, and shorter files are followed more reliably.

The agreement is written to outlast model releases, so it describes how you want to work and stays silent about any one model's habits. Rules that exist only to counter a model's quirk belong in settings, where a version bump can change them without touching the text: `outputStyle` for Claude Code, `model_verbosity` and `personality` for Codex, both in `agents.yaml`. Revisit the agreement when an agent keeps doing something you dislike across models, not when a vendor publishes a new prompting guide.

## Add and update shared skills

### Custom or forked skills

1. Put `SKILL.md` under `home/dot_agents/skills/<name>/`.
2. When Claude Code should see it too, add `home/dot_claude/skills/<name>/SKILL.md.tmpl` containing:

   ```gotemplate
   {{ include "dot_agents/skills/<name>/SKILL.md" -}}
   ```

3. When the skill is forked from an upstream repository, add its `name`, `repo`, `path`, and last-reviewed commit `ref` under `agents.skills.customized` in `home/.chezmoidata/agents.yaml`.

### Unmodified upstream skills

1. Add the skill's `name` and `repo` under `agents.skills.upstream` in `home/.chezmoidata/agents.yaml`.
2. Apply with `chezmoi apply`. The `run_onchange_after_10-agent-skills` script installs missing skills for Codex and Claude Code using `npx skills`, and `topgrade` updates them via `npx skills update --global`.

`github_cli_skills` is disabled in `home/.chezmoitemplates/topgrade.toml` because `gh skill` expects frontmatter metadata that chezmoi-managed skills omit and does not support root-`SKILL.md` repositories.

### Check for skill updates

- `dot-skills status` checks `agents.skills.upstream` with `npx skills check --global` and reports any newer upstream commits on `agents.skills.customized`.
- `dot-skills diff [skill]` prints the upstream patch since the recorded `ref` for customized skills without overwriting local edits.
- `dot-skills update` updates `agents.skills.upstream` globally and then runs the customized check.

## Secrets

Logins live in `~/.codex/auth.json`, `~/.claude/.credentials.json` on Linux, and the macOS keychain. Log in once on each machine; never copy those files into the repo.

Provider credentials and authentication headers also stay local. The merge preserves these unmanaged entries in `config.toml`, and chezmoi restricts the file to its owner.
