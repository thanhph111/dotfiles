## This machine

- This machine is declared in `~/.dotfiles/machines/daneel`. To change a tool, an agent version, a setting, or a service permanently, edit it there and run `mise -C ~ bootstrap --yes`. Never use an agent's own updater. The steps for each kind of change are in `~/.dotfiles/docs/guides/agent-vm.md`.
- For a one-off need, use `sudo apt install` or `mise x <tool>@<version>`. Those disappear when the machine is rebuilt.
- Applying does not restart agents. Use `mise run restart-agents`, and never restart the agent you are running in with `systemctl`.
- In a project of mine that was just cloned, run `mise trust` and `mise install` first. If its mise settings have an `[env]` section, for example, every mise tool such as `rg` or `node` fails there until you do.
