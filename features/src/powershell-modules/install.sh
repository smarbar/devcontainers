#!/usr/bin/env bash
# Runs as root while the image builds.
set -euo pipefail

if ! command -v pwsh >/dev/null; then
  echo "PowerShell isn't installed. Add ghcr.io/devcontainers/features/powershell as well." >&2
  exit 1
fi

export MODULES=${MODULES:-}
# shellcheck disable=SC2016 # PowerShell variables, not bash
pwsh -NoProfile -NonInteractive -Command '
  $ErrorActionPreference = "Stop"
  $ProgressPreference = "SilentlyContinue"
  $names = @($env:MODULES -split "," | ForEach-Object Trim | Where-Object { $_ })
  if (-not $names) { "No modules requested"; exit 0 }

  $common = @{ Repository = "PSGallery"; TrustRepository = $true; Scope = "AllUsers"; Quiet = $true }
  $latest = $names -notlike "*@*"
  if ($latest) { Install-PSResource -Name $latest @common }

  # Other modules can bring in a newer version (even a prerelease) as a dependency, and PowerShell loads the newest it finds.
  # So a pinned module is kept as the only version.
  foreach ($pin in $names -like "*@*") {
    $name, $version = $pin -split "@", 2
    Install-PSResource -Name $name -Version "[$version]" @common
    # Uninstall-PSResource can fail to find prereleases, so remove the folder. Modules shipped with PowerShell are left alone.
    Get-Module -ListAvailable -Name $name |
      Where-Object { $_.Version -ne $version -and $_.ModuleBase -notlike "$PSHOME*" } |
      ForEach-Object { Remove-Item -LiteralPath $_.ModuleBase -Recurse -Force }
  }

  $missing = $names | Where-Object {
    $name, $version = $_ -split "@", 2
    -not (Get-Module -ListAvailable -Name $name | Where-Object { -not $version -or $_.Version -eq $version })
  }
  if ($missing) { throw "Not installed: $($missing -join ", ")" }
  "Installed: $($names -join ", ")"
'
