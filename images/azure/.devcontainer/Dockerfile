# 1Password's own image, so Renovate can track the version
FROM 1password/op:2.44.0@sha256:c10e5bcacebcfe076103a1346db6844b40951ddefb6c9c74b0f54ef7c0892a53 AS op

FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

# Security fixes released since Microsoft last built the base image
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get upgrade -y && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

COPY --from=op /usr/local/bin/op /usr/local/bin/op

# Projects mount volumes here to keep logins. The folders must already belong to vscode, or the volumes end up owned by root.
# Azure CLI uses .azure and Az PowerShell uses .Azure.
RUN install -d -o vscode -g vscode /home/vscode/.azure /home/vscode/.Azure /home/vscode/.config /home/vscode/.config/gh && \
    install -d -m 700 -o vscode -g vscode /home/vscode/.kube

# On Windows, project folders appear as owned by root, and git refuses to use a repo owned by someone else.
# System config, because VS Code only copies your own .gitconfig in if the container doesn't already have one.
RUN git config --system --add safe.directory '/workspaces/*'
