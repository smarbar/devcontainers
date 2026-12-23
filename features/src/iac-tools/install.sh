#!/usr/bin/env bash
# Runs as root while the image builds. Versions come from the options in devcontainer-feature.json.
set -euo pipefail

trivy_version=${TRIVYVERSION:?}
checkov_version=${CHECKOVVERSION:?}
packer_version=${PACKERVERSION:?}

case $(uname -m) in
  x86_64)        trivy_arch=64bit packer_arch=amd64 ;;
  aarch64|arm64) trivy_arch=ARM64 packer_arch=arm64 ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends ca-certificates curl unzip python3 python3-venv
rm -rf /var/lib/apt/lists/*

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"

# download <base url> <file> <checksum file>: fails unless the file matches the publisher's checksum
download() {
  curl -fsSL --retry 3 -O "$1/$2"
  curl -fsSL --retry 3 -O "$1/$3"
  awk -v file="$2" '$2 == file' "$3" > expected
  [ -s expected ] || { echo "No checksum published for $2" >&2; exit 1; }
  sha256sum -c expected
}

if [ "$trivy_version" != none ]; then
  file=trivy_${trivy_version}_Linux-${trivy_arch}.tar.gz
  download "https://github.com/aquasecurity/trivy/releases/download/v${trivy_version}" \
    "$file" "trivy_${trivy_version}_checksums.txt"
  tar -xzf "$file" -C /usr/local/bin --no-same-owner trivy
fi

if [ "$packer_version" != none ]; then
  file=packer_${packer_version}_linux_${packer_arch}.zip
  download "https://releases.hashicorp.com/packer/${packer_version}" \
    "$file" "packer_${packer_version}_SHA256SUMS"
  unzip -q -o "$file" packer -d /usr/local/bin
fi

# Checkov gets its own venv so its dependencies can't clash with anything else
if [ "$checkov_version" != none ]; then
  python3 -m venv /opt/checkov
  /opt/checkov/bin/pip install --no-cache-dir --quiet "checkov==${checkov_version}"
  ln -sf /opt/checkov/bin/checkov /usr/local/bin/checkov
fi
