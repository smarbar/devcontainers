FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

# Projects mount volumes here to keep logins. The folders must already belong to vscode, or the volumes end up owned by root.
# Azure CLI uses .azure and Az PowerShell uses .Azure.
RUN install -d -o vscode -g vscode /home/vscode/.azure /home/vscode/.Azure /home/vscode/.config /home/vscode/.config/gh && \
    install -d -m 700 -o vscode -g vscode /home/vscode/.kube
