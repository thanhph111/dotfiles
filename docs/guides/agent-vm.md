# Always-on agent VM

Daneel is a headless Debian 13 virtual machine. Claude Code, Codex, and Antigravity run on it all day, and you steer them from a phone. They run every command without asking, which the files in [`agents`](../../machines/daneel/agents) set. Their instructions tell them to ask you once, in the conversation, before a push, and nothing else enforces that.

[mise](https://mise.jdx.dev/bootstrap.html) sets this machine up, not chezmoi. The folder [`machines/daneel`](../../machines/daneel) is the whole declaration: the machine gets what [`config.toml`](../../machines/daneel/config.toml) names and nothing else from this repo. Every tool has an exact version there, and [`mise.lock`](../../machines/daneel/mise.lock) holds its download address and checksum. The working agreement, the shared agent preferences, and the skills come from the same files that chezmoi reads, under [`home`](../../home).

The agents act as you. They use your Git name and email, your GitHub sign-in, and a signing key that lives on this machine. The hypervisor isolates the machine from the rest of the network.

## Apply a change

This repo is a project like any other on the machine, in `~/Documents/Projects/Personal/dotfiles`. `~/.config/mise` links to `machines/daneel` in it. Edit the declaration there and apply it:

```bash
mise -C ~ bootstrap --yes
```

Add `--update` to pull this repo first. `-C ~` matters: inside this repo, mise would also install the repo's own development tools.

Only that checkout is applied. A new Claude session in this repo works in its own worktree, so merge its change into the checkout first.

Applying is safe to repeat, and it never restarts a running agent. It first checks the declared versions against the lock and changes nothing if one is missing. If a later step fails, some files are already in place but the services may not be loaded, so fix the error and apply again.

To look before you apply, or to check for drift:

```bash
mise -C ~ bootstrap --dry-run
mise -C ~ bootstrap status --missing
```

Commit a change that should last. The machine's key can push to this repo after step 2 of the first run.

A change that you push from another computer needs none of this. The machine [pulls and applies it](#keep-projects-up-to-date) within ten minutes.

## First run

The machine must already have what its host provides: your user with passwordless `sudo`, an SSH server, swap, lingering turned on for your user, `git`, and the `mise` program in `/usr/local/bin`. Lingering means that systemd starts your services at boot without a login.

Connect over SSH as your own user, not through `su`, because the services need a real login session. Never forward your SSH agent to this machine. Agents run here unattended, and a forwarded agent would let them use your other keys.

### 1. Apply the declaration

```bash
git clone https://github.com/thanhph111/dotfiles.git ~/Documents/Projects/Personal/dotfiles
mkdir -p ~/.config
ln -s ~/Documents/Projects/Personal/dotfiles/machines/daneel ~/.config/mise
mise -C ~ bootstrap --yes
```

Log out and back in, so the shell finds the new tools. The services are now retrying in the background. That is expected until you finish step 3.

Do not use `mise bootstrap --from` here, not even with `--config-dir`. It runs inside the checkout, so it installs this repo's development tools too, and they replace the pinned versions of the same tools.

### 2. Register the machine's key on GitHub

The first apply generated a key without a passphrase, for signing commits and for GitHub. Print the public half:

```bash
cat ~/.ssh/id_ed25519.pub
```

Open [GitHub's new SSH key page](https://github.com/settings/ssh/new) in your own browser and add this key twice, once as an authentication key and once as a signing key. Using the browser keeps the permission to manage keys out of the token stored on this machine.

Connect once and compare the fingerprint with [GitHub's published fingerprints](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints) before you accept it. Agents cannot answer this question later:

```bash
ssh -T git@github.com
```

### 3. Sign in

```bash
gh auth login --hostname github.com --git-protocol ssh --skip-ssh-key --scopes read:packages --web
claude auth login
codex login --device-auth
agy login --no-browser
```

Claude Code must use a claude.ai account here. Remote control does not work with an API key.

Claude also asks one question before it accepts remote control, and a service cannot answer it. Start it once in the projects folder:

```bash
cd ~/Documents/Projects && claude remote-control
```

Answer `y`, wait until it connects, and stop it with `ctrl+c`.

Restart the services so they use the sign-ins now:

```bash
mise run restart-agents
```

Print a short-lived pairing code for Codex and enter it on the phone:

```bash
codex remote-control pair
```

Antigravity shows the machine under the name that `agy remote-control status` prints.

The settings only say which Claude plugins should be on. Install them once:

```bash
jq -r '.enabledPlugins | keys[]' ~/.claude/settings.json | xargs -n 1 claude plugin install
```

They do not update by themselves here, because the update switch covers plugins too. Use `claude plugin update <plugin>`. The two language server plugins stay idle until `pyright-langserver` or `rust-analyzer` is on `PATH`, for example from a project's own mise tools.

### 4. Clone your projects

Projects live in `~/Documents/Projects`, under `Personal` or `Work`. Claude serves one folder per service, and the service for `~/Documents/Projects` is always on. Its entry in the Claude app reaches every project, so that one entry is enough for most work. From the phone, open a session there and ask it to clone a repository or to work in one.

Over SSH, clone a project yourself and let mise set it up. This repo is already in place and needs only the second command:

```bash
git clone git@github.com:<owner>/<project>.git ~/Documents/Projects/Personal/<project>
cd ~/Documents/Projects/Personal/<project> && mise trust && mise install
```

Install the project's Git hooks with its own setup task, which is `mise run setup` in this repo.

The `homelab` command only starts a task in the private infrastructure repository. After you clone that repository, run this in it once:

```bash
mise run homelab init --entry guest
```

The guest entry is read-only and needs no login. The command writes a settings file with the path of the checkout and the name of the environment.

From then on, the machine [keeps the clone up to date](#keep-projects-up-to-date).

#### Give a project its own entry

A project can also have its own entry in the Claude app. Sessions there start in the project's folder, load the project's own Claude settings, and get a worktree each, so several can change files at once. Sessions in the `~/Documents/Projects` entry have no worktrees and share the files.

Do this only for a project where you often start sessions. Every entry holds one empty session that Claude opens when its service starts. It takes about 50 MB and shows in the app's session list. If you archive or delete it, Claude opens a new one at the next start.

```bash
mise run add-project ~/Documents/Projects/Personal/<project>
```

The project must be a Git repository. The task trusts it for Claude and for mise without asking, and installs its mise tools. The trust also covers the project's worktrees. Running the task again is safe.

Turn the entry off again with this command. The clone and the trust stay, so `add-project` brings it back in seconds:

```bash
systemctl --user disable --now "$(systemd-escape --template=claude-remote-control@.service 'Documents/Projects/Personal/<project>')"
```

These entries are recorded only on this machine, so the projects' names stay out of this public repo.

### 5. Test a cold reboot

Run `sudo reboot` and do not log in. Check from the phone that Codex, Antigravity, the Claude projects folder, and every project with its own entry come back, and start a session in each.

## Check the services

```bash
systemctl --user list-units --all 'codex-remote-control*' 'antigravity-cli-daemon*' 'claude-remote-control*'
```

```bash
journalctl --user --unit=codex-remote-control.service --lines=50
```

A service that fails tries again every 30 seconds and never gives up, so it recovers by itself after an outage or a new sign-in. Codex stays `active` even when it is signed out, so read its journal. If the journal of a Claude service says that `Enable Remote Control?` got no answer, answer the question as in step 3 of the first run.

When the machine runs out of memory, the kernel kills one process, usually a large build. The service and its other sessions keep running.

Do not run `codex remote-control start`, `agy remote-control start`, or `agy remote-control stop`. Each of them manages a server of its own outside this declaration. If someone did, apply again and restart the agents.

## Keep projects up to date

Every ten minutes, a timer runs [`pull-projects`](../../machines/daneel/git/pull-projects). It fetches every Git repository in `~/Documents/Projects/Personal` and `~/Documents/Projects/Work`, and fast-forwards the branch that is checked out, which means it only adds the remote's new commits on top. The first apply turns the timer on. It finds the projects by looking in those folders, so a new clone needs no setup and no project is named in this public repo.

It never merges, rebases, or overwrites. A project stays as it is, and the journal says why, when its branch has diverged from the remote or when the new commits touch a file with uncommitted changes. A branch that has no remote one is only fetched.

This repo is the exception, because its checkout is also the machine's live configuration. When new commits arrive, the script applies them too, and it tries again at every run until an apply succeeds. While the checkout has uncommitted changes, it does neither. Applying does not restart the agents, so a new agent version still needs [a restart](#restart-the-agents).

Pull now instead of waiting, and see what the last runs did:

```bash
systemctl --user start pull-projects.service
journalctl --user --identifier=pull-projects --lines=50
```

The service fails only when a fetch or the apply failed. To pause it, for example while you test an older version of this repo, stop the timer. It comes back at the next apply or reboot:

```bash
systemctl --user stop pull-projects.timer
```

A folder without a Git remote cannot be pulled. The computer that owns it has to send it here.

## Start the usage windows before work

Each subscription has a five-hour usage window that starts at the first request. Early every morning, a timer for each vendor sends one tiny request, so the resets fall inside the working day. This adds nothing to the weekly limits. The times are in [`usage-warmup@.timer`](../../machines/daneel/systemd/usage-warmup@.timer), and each vendor's request is in its own service beside it.

See when they run next, and what failed:

```bash
systemctl --user list-timers 'usage-warmup@*'
systemctl --user list-units --failed 'usage-warmup@*'
```

A request that succeeds does not prove that a window started, so each service also logs the reset time that the vendor reports. Compare the two runs of the day, above all after an upgrade:

```bash
TZ=Asia/Ho_Chi_Minh journalctl --user --since=today --grep='window resets'
```

If both runs show about 11:00, the 06:01 run started the window. If the 07:31 run shows about 12:30, look at the 06:01 line. A reset before 07:31 there means that a window from the night was still open, which is harmless. Any other time means that the 06:01 request did not start a window, or that the vendor reset everyone's limits in between, which OpenAI often does for Codex. If a vendor has no line, read its whole log. `--unit` can miss lines here, so use the name:

```bash
journalctl --user --identifier=usage-warmup@codex --since=-1d
```

To turn one vendor off, delete its timer's name from the `final` hook in `config.toml`, then run:

```bash
systemctl --user disable --now usage-warmup@codex.timer
```

## Restart the agents

Restart every agent service, including the ones for Claude projects:

```bash
mise run restart-agents
```

Restart one service:

```bash
mise run restart-agents codex-remote-control
```

The restart happens ten seconds later in a separate systemd job, so an agent can ask for its own restart and still finish its sentence. A restart interrupts work in progress. Claude services come back within seconds, as the same entries with the same sessions. A conversation that was open on the phone reconnects when you send it the next message.

## Change a version

To upgrade one agent or tool, or to go back to an older version, edit its version in `config.toml`, record the new checksum, and apply:

```bash
mise -C ~ lock --global codex
mise -C ~ bootstrap --yes
mise run restart-agents codex-remote-control
```

An apply without the `lock` step stops with an error, because only what the lock holds may install. This rule covers applying only. `mise x <tool>@<version>` still runs any version for a one-off need. A service keeps the old program until it restarts. This prints the program it runs now:

```bash
readlink "/proc/$(systemctl --user show -P MainPID codex-remote-control)/exe"
```

The older version stays on disk. `mise prune --yes` removes versions that nothing asks for.

The agents' own updaters are off. After an upgrade, read the comments in the [service files](../../machines/daneel/systemd) and in [`agents/agy`](../../machines/daneel/agents/agy): they rely on behavior that the vendors do not document and can change without notice.

## Upgrade mise

The machine's host installs `mise` once, when it creates the disk. On a running machine, replace the program yourself. Take the checksum for `linux-x64` from `SHASUMS256.txt` on the [release page](https://github.com/jdx/mise/releases):

```bash
version=<version>
checksum=<sha256>
curl -fLo /tmp/mise "https://github.com/jdx/mise/releases/download/v$version/mise-v$version-linux-x64"
echo "$checksum  /tmp/mise" | sha256sum --check && sudo install -m 0755 /tmp/mise /usr/local/bin/mise
mise -C ~ bootstrap --yes
```

Then put the same version and checksum in the host's configuration, so a rebuilt machine gets them too. Raise `min_version` in `config.toml` only when the declaration needs the newer release.

## Remove something

Deleting an entry from `config.toml` leaves its result on the machine, and `status` does not report it. Remove both:

| What              | How                                                                                                 |
| ----------------- | --------------------------------------------------------------------------------------------------- |
| A file            | Replace its entry with `{ mode = "absent" }`, apply, then delete the entry.                         |
| A Debian package  | Replace `"latest"` with `{ state = "absent" }`, apply, then delete the entry.                       |
| A tool            | Delete the entry, run `mise -C ~ lock --global` and `mise prune --yes`.                             |
| A key in settings | Delete it from the source file and from the agent's own settings file.                              |
| A skill           | Delete its folder from the repo, from `~/.agents/skills`, and from `~/.claude/skills`.              |
| A service         | Run `systemctl --user disable --now <unit>`, then remove its file and its name in the `final` hook. |

A project is not in `config.toml`. If it has [its own entry](#give-a-project-its-own-entry), turn that off, then delete its folder.

A list in a settings file is replaced as a whole. Keys that the declaration does not name, such as `permissions.allow`, stay as the agent wrote them.

## What stays on the machine

Nothing here is in the repo. A rebuilt machine needs it again.

| Item                                          | Where                                  |
| --------------------------------------------- | -------------------------------------- |
| SSH key for signing and GitHub                | `~/.ssh/id_ed25519`                    |
| Sign-ins for `gh`, Claude, Codex, Antigravity | Each tool's own files                  |
| Cloned projects                               | `~/Documents/Projects`                 |
| Projects with their own Claude entry          | Enabled `claude-remote-control@` units |
| Folders that Claude trusts                    | `~/.claude.json`                       |
| Work identity and tokens for Git              | `~/.gitconfig` and the files it names  |
| Installed Claude plugins                      | `~/.claude/plugins`                    |
| Settings for the `homelab` command            | `~/.config/homelab/config`             |

## Rebuild

Push unfinished work from every project first. On the new machine, repeat the first run, clone each project again, and delete the old machine's key from GitHub.

## Work repositories

Git reads `~/.gitconfig` last, and the declaration never changes that file once it exists. Use it to give one organization its own identity and token without naming the organization in this repo:

```gitconfig
[includeIf "gitdir:~/Documents/Projects/Work/"]
    path = ~/.config/git/config-<name>

[credential "https://github.com/<organization>"]
    helper =
    helper = store --file ~/.config/git/credentials-<name>
```

Put the work email under `[user]` in `config-<name>`. The credentials file holds one line, and only you may read it:

```bash
install -m 0600 /dev/null ~/.config/git/credentials-<name>
```

```text
https://x-access-token:<fine-grained-token>@github.com
```

Clone those repositories over HTTPS into `~/Documents/Projects/Work`. The empty `helper =` line stops Git from trying another helper first.
