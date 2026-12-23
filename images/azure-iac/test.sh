#!/usr/bin/env bash
# Runs inside the built image as the vscode user, after scripts/test-lib.sh.
# shellcheck disable=SC2016 # single quotes are deliberate: the inner shell expands them

check user      bash -c '[ "$(id -un)" = vscode ] && id -un'
check az        az version --query '"azure-cli"' -o tsv
check bicep     bicep --version
check az-bicep  az bicep version
check gh        gh --version
check terraform terraform version
check tflint    tflint --version
check packer    packer version
check trivy     trivy --version
check checkov   checkov --version
check git       git --version
check logins    bash -c 'touch ~/.azure/.w ~/.config/gh/.w && rm ~/.azure/.w ~/.config/gh/.w && echo "login folders are writable"'

finish
