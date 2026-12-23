#!/usr/bin/env bash
# Runs as root while the image builds. Versions come from the options in devcontainer-feature.json.
set -euo pipefail

case $(uname -m) in
  x86_64)        arch=amd64 ;;
  aarch64|arm64) arch=arm64 ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends ca-certificates curl unzip
rm -rf /var/lib/apt/lists/*

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"

# download <base url> <file> <checksum file>: fails unless the file matches the publisher's checksum
download() {
  local expected
  curl -fsSL --retry 3 -o "$2" "$1/$2"
  curl -fsSL --retry 3 -o sums "$1/$3"
  # Either a list of "<hash>  <file>" lines, or a file holding only the hash
  expected=$(awk -v file="$2" 'NF == 1 || $2 == file { print $1; exit }' sums)
  [ -n "$expected" ] || { echo "No checksum published for $2" >&2; exit 1; }
  echo "$expected  $2" | sha256sum -c -
}

# install_tar <base url> <file> <checksum file> <path of the binary in the archive>
install_tar() {
  download "$1" "$2" "$3"
  tar -xzf "$2" "$4"
  install -m 755 "$4" /usr/local/bin/
}

github=https://github.com

if [ "${KUBECTLVERSION:?}" != none ]; then
  download "https://dl.k8s.io/release/v$KUBECTLVERSION/bin/linux/$arch" kubectl kubectl.sha256
  install -m 755 kubectl /usr/local/bin/
fi

if [ "${HELMVERSION:?}" != none ]; then
  file=helm-v$HELMVERSION-linux-$arch.tar.gz
  install_tar https://get.helm.sh "$file" "$file.sha256sum" "linux-$arch/helm"
fi

if [ "${KUBELOGINVERSION:?}" != none ]; then
  file=kubelogin-linux-$arch.zip
  download "$github/Azure/kubelogin/releases/download/v$KUBELOGINVERSION" "$file" "$file.sha256"
  unzip -q "$file"
  install -m 755 "bin/linux_$arch/kubelogin" /usr/local/bin/
fi

if [ "${CILIUMVERSION:?}" != none ]; then
  file=cilium-linux-$arch.tar.gz
  install_tar "$github/cilium/cilium-cli/releases/download/v$CILIUMVERSION" "$file" "$file.sha256sum" cilium
fi

if [ "${HUBBLEVERSION:?}" != none ]; then
  file=hubble-linux-$arch.tar.gz
  install_tar "$github/cilium/hubble/releases/download/v$HUBBLEVERSION" "$file" "$file.sha256sum" hubble
fi

if [ "${K9SVERSION:?}" != none ]; then
  install_tar "$github/derailed/k9s/releases/download/v$K9SVERSION" "k9s_Linux_$arch.tar.gz" checksums.sha256 k9s
fi

if [ "${KUBECOLORVERSION:?}" != none ]; then
  install_tar "$github/kubecolor/kubecolor/releases/download/v$KUBECOLORVERSION" \
    "kubecolor_${KUBECOLORVERSION}_linux_$arch.tar.gz" checksums.txt kubecolor
fi
