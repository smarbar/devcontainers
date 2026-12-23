#!/usr/bin/env bash
# Runs inside the built image as the vscode user, after scripts/test-lib.sh.
# shellcheck disable=SC2016 # single quotes are deliberate: the inner shell expands them

check user      bash -c '[ "$(id -un)" = vscode ] && id -un'
check kubectl   kubectl version --client
check helm      helm version --short
check kubelogin bash -c 'kubelogin --version | grep -i "git hash"'
check cilium    cilium version --client
check hubble    hubble version
check k9s       k9s version -s
check kubecolor kubecolor --kubecolor-version
check az        az version --query '"azure-cli"' -o tsv
check gh        gh --version
check git       git --version
check logins    bash -c 'for d in .azure .kube .config/gh; do touch ~/$d/.w && rm ~/$d/.w || exit 1; done; echo "login folders are writable"'
check chart     bash -c 'cd "$(mktemp -d)" && helm create demo >/dev/null && helm lint demo >/dev/null && helm template demo | grep -c "^kind:" | sed "s/$/ objects rendered/"'
check kustomize bash -c 'cd "$(mktemp -d)" && printf "configMapGenerator:\n- name: demo\n  literals: [a=b]\n" > kustomization.yaml && kubectl kustomize . | grep -o "kind: ConfigMap"'

finish
