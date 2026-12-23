#!/usr/bin/env bash
# Runs inside the built image as the vscode user, after scripts/test-lib.sh.
# shellcheck disable=SC2016 # single quotes are deliberate: the inner shell expands them

ps() { pwsh -NoProfile -NonInteractive -Command "\$ErrorActionPreference = 'Stop'; $1"; }

check user     bash -c '[ "$(id -un)" = vscode ] && id -un'
check pwsh     ps '$PSVersionTable.PSVersion.ToString()'
check az       az version --query '"azure-cli"' -o tsv
check bicep    bicep --version
check az-bicep az bicep version
check gh       gh --version
check terraform terraform version
check tflint   tflint --version
check tf-docs  terraform-docs --version
check op       op --version
check packer   packer version
check trivy    trivy --version
check checkov  checkov --version
check kubectl  kubectl version --client
check helm     helm version --short
check kubelogin bash -c 'kubelogin --version | grep -i "git hash"'
check cilium   cilium version --client
check hubble   hubble version
check k9s      k9s version -s
check kubecolor kubecolor --kubecolor-version
check git      git --version
# The same situation as a project folder on Windows: a repo in /workspaces that belongs to root
check git-owner bash -c 'sudo git init -q /workspaces/demo && git -C /workspaces/demo status -sb'
check logins   bash -c 'for d in .azure .Azure .kube .config/gh; do touch ~/$d/.w && rm ~/$d/.w || exit 1; done; echo "login folders are writable"'

for module in Az.Accounts Az.Resources Az.ResourceGraph GuestConfiguration dbatools ImportExcel PSDocs.Azure PSRule.Rules.Azure; do
  check "$module" ps "(Import-Module $module -PassThru | Where-Object Name -eq $module).Version.ToString()"
done
check modules ps '
  $missing = "Az", "Az.Tools.Predictor", "PSRule.Monitor", "PSRule.Rules.AzureDevOps", "PSRule.Rules.CAF",
             "PSRule.Rules.GitHub", "PSRule.Rules.Kubernetes" | Where-Object { -not (Get-Module -ListAvailable $_) }
  if ($missing) { throw "missing: $missing" }; "the rest are installed"'

work=$(mktemp -d)
cat > "$work/sample.Tests.ps1" <<'PS'
Describe 'sample' { It 'adds' { 1 + 1 | Should -Be 2 } }
PS
cat > "$work/main.bicep" <<'BICEP'
param location string = 'uksouth'
resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: 'stsample001'
  location: location
  sku: { name: 'Standard_LRS' }
  kind: 'StorageV2'
}
BICEP
check pester   ps "\$r = Invoke-Pester '$work' -PassThru -Output None; if (\$r.PassedCount -ne 1) { throw 'Pester did not run the test' }; 'ran a test'"
check analyzer ps "\$r = Invoke-ScriptAnalyzer -ScriptDefinition 'gci'; if (\$r.RuleName -notcontains 'PSAvoidUsingCmdletAliases') { throw 'no finding' }; 'found the planted issue'"
check PSRule   ps '$v = (Get-Module -ListAvailable PSRule).Version -join ", "; if ($v -ne "2.9.0") { throw "expected only 2.9.0, found $v" }; $v'
# Rules only run on the storage account if PSRule can expand Bicep
check psrule   ps "Set-Location '$work'; \$r = Invoke-PSRule -Module PSRule.Rules.Azure -InputPath main.bicep -Format File -Option @{ 'Configuration.AZURE_BICEP_FILE_EXPANSION' = \$true } -WarningAction Ignore; \$n = @(\$r | Where-Object TargetName -eq stsample001).Count; if (-not \$n) { throw 'Bicep was not expanded' }; \"ran \$n rules against Bicep\""
rm -rf "$work"

check chart    bash -c 'cd "$(mktemp -d)" && helm create demo >/dev/null && helm lint demo >/dev/null && helm template demo | grep -c "^kind:" | sed "s/$/ objects rendered/"'
check kustomize bash -c 'cd "$(mktemp -d)" && printf "configMapGenerator:\n- name: demo\n  literals: [a=b]\n" > kustomization.yaml && kubectl kustomize . | grep -o "kind: ConfigMap"'
check tf-plan  bash -c 'cd "$(mktemp -d)" && printf "output \"x\" {\n  value = 1\n}\n" > main.tf && terraform init -input=false >/dev/null && terraform validate -no-color'
check op-run   bash -c 'DEMO=plain op run -- printenv DEMO'
check tf-readme bash -c 'cd "$(mktemp -d)" && printf "variable \"demo_name\" {\n  type = string\n}\n" > variables.tf && terraform-docs markdown table . | grep "demo"'

finish
