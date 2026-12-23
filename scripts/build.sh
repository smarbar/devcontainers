#!/usr/bin/env bash
# Builds and tests one image locally: scripts/build.sh azure-iac [tag]
set -euo pipefail
export MSYS_NO_PATHCONV=1 # stops Git Bash rewriting container paths

name=${1:?usage: scripts/build.sh <image> [tag]}
tag=${2:-ghcr.io/smarbar/devcontainers/$name:local}
cd "$(dirname "${BASH_SOURCE[0]}")/.."

rm -rf "images/$name/.devcontainer/iac-tools"
cp -R features/src/iac-tools "images/$name/.devcontainer/iac-tools"

devcontainer build --workspace-folder "images/$name" --image-name "$tag"
docker run --rm -i -u vscode "$tag" bash -s < "images/$name/test.sh"
