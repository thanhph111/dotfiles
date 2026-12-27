#!/bin/sh

# Desktop, cloud, and app-specific environment.
#
# These are exported because child processes need to see them.  App aliases and
# interactive helpers belong in interactive modules instead.

# Qt/Kvantum.
export QT_STYLE_OVERRIDE=kvantum

# IBus Bamboo and other input-method aware apps.
export GTK_IM_MODULE=ibus
export QT_IM_MODULE=ibus
export XMODIFIERS=@im=ibus
export QT4_IM_MODULE=ibus
export CLUTTER_IM_MODULE=ibus
export GLFW_IM_MODULE=ibus

# Secretive / 1Password SSH agents on macOS.
#
# Keep real forwarded SSH agents, but prefer the local app agent over macOS's
# default launchd socket. Git SSH signing needs the key-holding agent directly.
dotfiles_ssh_agent=
if [ -S "$HOME/Library/Containers/com.maxgoedjen.Secretive.SecretAgent/Data/socket.ssh" ]; then
    dotfiles_ssh_agent="$HOME/Library/Containers/com.maxgoedjen.Secretive.SecretAgent/Data/socket.ssh"
elif [ -S "$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock" ]; then
    dotfiles_ssh_agent="$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
fi

if [ -n "$dotfiles_ssh_agent" ]; then
    if [ -z "${SSH_AUTH_SOCK:-}" ] || [ ! -S "$SSH_AUTH_SOCK" ]; then
        export SSH_AUTH_SOCK="$dotfiles_ssh_agent"
    elif [ -z "${SSH_CONNECTION:-}${SSH_CLIENT:-}" ]; then
        case "$SSH_AUTH_SOCK" in
        /var/run/com.apple.launchd.*/Listeners)
            export SSH_AUTH_SOCK="$dotfiles_ssh_agent"
            ;;
        esac
    fi
fi
unset dotfiles_ssh_agent

# AWS CLI.  Keep credentials and history out of $HOME.
if dotfiles_command_exists aws; then
    export AWS_CONFIG_FILE="$XDG_CONFIG_HOME/aws/config"
    export AWS_CLI_HISTORY_FILE="$XDG_CONFIG_HOME/aws/history"
    export AWS_CREDENTIALS_FILE="$XDG_CONFIG_HOME/aws/credentials"
    export AWS_SHARED_CREDENTIALS_FILE="$XDG_CONFIG_HOME/aws/shared-credentials"
    export SAM_CLI_TELEMETRY=0
fi

# Azure CLI.
export AZURE_CONFIG_DIR="$XDG_DATA_HOME/azure"
export AZURE_DEVOPS_CACHE_DIR="$XDG_CACHE_HOME/azure-devops"

# Modal.
export MODAL_CONFIG_PATH="$XDG_CONFIG_HOME/modal.toml"

# Docker, Kubernetes, and Minikube.
#
# Every kubeconfig sits in ~/.config/kube as <cluster>.yaml: a real file when a
# task writes it there, or a symlink to the file that its owner keeps, so no
# credential is ever copied. Radar scans the same folder. KUBECONFIG lists them
# after a state file that takes the current context, so switching never rewrites
# another owner's file; a symlink whose target is missing is left out. A new
# kubeconfig shows up in the next shell. KUBECACHEDIR moves kubectl's discovery
# and HTTP caches, so kubectl no longer uses ~/.kube.
export DOCKER_CONFIG="$XDG_CONFIG_HOME/docker"
KUBECONFIG="$XDG_STATE_HOME/kube/config$(
    find "$XDG_CONFIG_HOME/kube" -mindepth 1 -maxdepth 1 -name '*.yaml' 2>/dev/null | sort |
        while IFS= read -r dotfiles_kubeconfig; do
            if [ -f "$dotfiles_kubeconfig" ]; then
                printf ':%s' "$dotfiles_kubeconfig"
            fi
        done
)"
export KUBECONFIG
export KUBECACHEDIR="$XDG_CACHE_HOME/kube"
export MINIKUBE_HOME="$XDG_DATA_HOME/minikube"

# Ansible.  ANSIBLE_HOME is the root for Ansible's per-user defaults: installed
# collections and roles, the Galaxy cache and token, and control-path sockets.
export ANSIBLE_HOME="$XDG_DATA_HOME/ansible"

# CUDA.
export CUDA_CACHE_PATH="$XDG_CACHE_HOME/nv"

# Claude Code.
export CLAUDE_CODE_MAX_OUTPUT_TOKENS=64000
export CLAUDE_CODE_DISABLE_AUTO_MEMORY=1
