#!/usr/bin/env bash
# Runs inside the built image as the vscode user, after scripts/test-lib.sh.
# shellcheck disable=SC2016 # single quotes are deliberate: the inner shell expands them

ps() { pwsh -NoProfile -NonInteractive -Command "\$ErrorActionPreference = 'Stop'; $1"; }

check user     bash -c '[ "$(id -un)" = vscode ] && id -un'
check pwsh     ps '$PSVersionTable.PSVersion.ToString()'
check az       az version --query '"azure-cli"' -o tsv
check bicep    bicep --version
check gh       gh --version
check git      git --version
check logins   bash -c 'for d in .azure .Azure .config/gh; do touch ~/$d/.w && rm ~/$d/.w || exit 1; done; echo "login folders are writable"'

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

finish
