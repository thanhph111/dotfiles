# Features

Features are things dotfiles manages.

A feature can install packages, start a service, change a system setting, write config, or manage a firewall rule.

[`features.yaml`](../../home/.chezmoidata/features.yaml) is the single owner of every per-OS feature key and default value (`features.linux`, `features.darwin`, `features.windows`). Profiles and machines override those defaults under their own `features` block.

## Feature groups

| Group      | Meaning                                              |
| ---------- | ---------------------------------------------------- |
| `install`  | Package managers and their manifest choices.         |
| `tools`    | User-level tool setup, such as mise.                 |
| `user`     | User-scoped environment and preferences.             |
| `input`    | Keyboard, mouse, and pointing-device behavior.       |
| `desktop`  | Desktop settings, GNOME, avatars, and GUI behavior.  |
| `system`   | Operating system settings.                           |
| `security` | Trust-sensitive system setup.                        |
| `network`  | Firewall and network policy.                         |
| `services` | Services that dotfiles starts, stops, or configures. |
| `apps`     | App-specific setup that is not only package install. |

## Platform invariants

- **Linux firewall ownership:** Services never open firewall ports by themselves. `features.linux.network.ufw` owns UFW firewall policy in one place (including port rules and optional interface-scoped CIDR rules such as k3s pod and service subnets), paired with strict reverse-path filtering (`network.reverse_path_filter`) where enabled.
- **Windows is client-only:** Windows is treated as a desktop and client OS here. Dotfiles does not install or start OpenSSH Server on Windows, and elevated-shell settings such as `input.natural_scroll` stay off by default.

## Add a feature

Only add a feature when a script or template reads it. Declare its default in [`features.yaml`](../../home/.chezmoidata/features.yaml) rather than adding speculative flags before real code uses them.
