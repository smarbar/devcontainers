FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

# Projects mount volumes here to keep logins. The folders must already belong to vscode, or the volumes end up owned by root.
RUN install -d -o vscode -g vscode /home/vscode/.azure /home/vscode/.config /home/vscode/.config/gh && \
    install -d -m 700 -o vscode -g vscode /home/vscode/.kube
