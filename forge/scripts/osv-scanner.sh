#!/bin/sh
# Runs osv-scanner of a pinned version. The binary is downloaded once, checked against the checksum
# its release publishes, and cached. Arguments go to osv-scanner: scripts/osv-scanner.sh scan source -r .
set -eu

VERSION=${OSV_SCANNER_VERSION:-v2.8.1}

case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) asset=osv-scanner_linux_amd64 ;;
  Linux-aarch64 | Linux-arm64) asset=osv-scanner_linux_arm64 ;;
  Darwin-arm64) asset=osv-scanner_darwin_arm64 ;;
  Darwin-x86_64) asset=osv-scanner_darwin_amd64 ;;
  *) echo "osv-scanner.sh: unsupported platform $(uname -s)-$(uname -m)" >&2; exit 2 ;;
esac

dir=${XDG_CACHE_HOME:-$HOME/.cache}/osv-scanner/$VERSION
bin=$dir/$asset

if [ ! -x "$bin" ]; then
  base=https://github.com/google/osv-scanner/releases/download/$VERSION
  mkdir -p "$dir"
  curl -fsSL "$base/$asset" -o "$bin.part"
  curl -fsSL "$base/osv-scanner_SHA256SUMS" -o "$dir/SHA256SUMS"
  expected=$(grep " $asset\$" "$dir/SHA256SUMS" | cut -d' ' -f1)
  actual=$( (sha256sum "$bin.part" 2>/dev/null || shasum -a 256 "$bin.part") | cut -d' ' -f1)
  if [ -z "$expected" ] || [ "$expected" != "$actual" ]; then
    rm -f "$bin.part"
    echo "osv-scanner.sh: checksum mismatch for $asset" >&2
    exit 1
  fi
  chmod +x "$bin.part"
  mv "$bin.part" "$bin"
fi

status=0
"$bin" "$@" || status=$?

# 128: nothing to scan, a project without lockfiles. It is not an error, and a report that is asked for
# is written empty so the readers of it find a file.
if [ "$status" = 128 ]; then
  echo "osv-scanner.sh: no lockfile or manifest to scan" >&2
  previous=
  for argument in "$@"; do
    if [ "$previous" = --output-file ]; then
      echo '{"results":[]}' > "$argument"
    fi
    previous=$argument
  done
  status=0
fi

exit "$status"
