# Dotfiles docs

These docs are organized around the work you are doing.

## First read

- [Set up a machine](./setup.md): install chezmoi, pick a profile, and run the first apply.
- [Config model](./model.md): how facts, features, profiles, machines, and local answers fit together.

## Reference

Use these when you need the shape of the data.

- [Facts](./reference/facts.md): machine and user identity fields.
- [Features](./reference/features.md): repo-managed behavior such as packages, services, firewall policy, and desktop setup.
- [Profiles and machines](./reference/profiles-and-machines.md): how reusable shapes and known hosts are written.
- [Manifests](./reference/manifests.md): package, app, extension, and settings lists.
- [Resolvers](./reference/resolvers.md): final JSON answers that scripts and templates read.

## Guides

Use these when you are making a change.

- [Add a machine](./guides/add-machine.md)
- [Always-on agent VM](./guides/agent-vm.md): the one machine that mise sets up instead of chezmoi
- [Change manifests](./guides/change-manifests.md)
- [Git signing](./guides/git-signing.md)
- [Remote access](./guides/remote-access.md)
- [Terminal sessions](./guides/terminal-sessions.md)
- [Operation commands](./guides/operation-commands.md)
- [AI tools](./guides/ai-tools.md)
- [Shell startup](./guides/shell-startup.md)
- [Spotifyd](./guides/spotifyd.md)
- [Checks](./guides/checks.md)

### Dormant Debian host guides

Off by default and unused by active machines, kept while their Linux chezmoi scripts remain in the repo:

- [k3s](./guides/k3s.md)
- [NVIDIA containers](./guides/nvidia-containers.md)
