#!/usr/bin/env bash
# Builds and tests one image locally: scripts/build.sh azure-iac [tag]
set -euo pipefail
export MSYS_NO_PATHCONV=1 # stops Git Bash rewriting container paths

name=${1:?usage: scripts/build.sh <image> [tag]}
tag=${2:-ghcr.io/smarbar/devcontainers/$name:local}
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# Copy in this repo's features that the image uses (written as "./<feature>" in its devcontainer.json)
for feature in features/src/*/; do
  feature=$(basename "$feature")
  rm -rf "images/$name/.devcontainer/$feature"
  if grep -q "\"\./$feature\"" "images/$name/.devcontainer/devcontainer.json"; then
    cp -R "features/src/$feature" "images/$name/.devcontainer/$feature"
  fi
done

devcontainer build --workspace-folder "images/$name" --image-name "$tag"
cat scripts/test-lib.sh "images/$name/test.sh" | docker run --rm -i -u vscode "$tag" bash -s
