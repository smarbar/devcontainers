#!/usr/bin/env bash
# Runs inside the built image as the vscode user.
set -uo pipefail

fail=0
check() {
  local name=$1 out
  shift
  if out=$("$@" 2>&1); then
    printf '  ok    %-10s %s\n' "$name" "$(head -n 1 <<<"$out")"
  else
    printf '  FAIL  %-10s %s\n' "$name" "$(head -n 3 <<<"$out")"
    fail=1
  fi
}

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

if [ "$fail" -ne 0 ]; then
  echo "Checks FAILED"
  exit 1
fi
echo "All checks passed"
