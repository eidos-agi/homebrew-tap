#!/usr/bin/env bash
# Bump Formula/surfari.rb to a GitHub release of eidos-agi/surfari.
#
# Usage:
#   ./scripts/bump-surfari.sh              # latest release
#   ./scripts/bump-surfari.sh v0.32.2      # pin tag
#
# Requires: curl, shasum (or sha256sum), gh (only when tag omitted).
set -euo pipefail

REPO="${EIDOS_SURFARI_REPO:-eidos-agi/surfari}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FORMULA="${ROOT}/Formula/surfari.rb"
TAG="${1:-}"

sha256_file() {
  if command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    sha256sum "$1" | awk '{print $1}'
  fi
}

if [[ -z "$TAG" ]]; then
  TAG="$(gh release view -R "$REPO" --json tagName -q .tagName)"
fi
VERSION="${TAG#v}"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

fetch_sha() {
  local asset="$1"
  local url="https://github.com/${REPO}/releases/download/${TAG}/${asset}"
  echo "Fetching ${url}" >&2
  curl -fsSL -o "${TMP}/${asset}" "$url"
  sha256_file "${TMP}/${asset}"
}

SHA_DARWIN_ARM64="$(fetch_sha agent-browser-darwin-arm64)"
SHA_DARWIN_X64="$(fetch_sha agent-browser-darwin-x64)"
SHA_LINUX_X64="$(fetch_sha agent-browser-linux-x64)"
SHA_LINUX_ARM64="$(fetch_sha agent-browser-linux-arm64)"

cat > "$FORMULA" <<EOF
class Surfari < Formula
  desc "Eidos-AGI browser automation CLI (Surfari)"
  homepage "https://github.com/${REPO}"
  version "${VERSION}"
  license "Apache-2.0"

  # Prebuilt release assets still use the upstream cargo name agent-browser-*.
  # This formula installs them as \`surfari\` (product name).
  # See: https://github.com/${REPO}/blob/main/docs/EIDOS_UPGRADE.md

  on_macos do
    on_arm do
      url "https://github.com/${REPO}/releases/download/v#{version}/agent-browser-darwin-arm64"
      sha256 "${SHA_DARWIN_ARM64}"
    end
    on_intel do
      url "https://github.com/${REPO}/releases/download/v#{version}/agent-browser-darwin-x64"
      sha256 "${SHA_DARWIN_X64}"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/${REPO}/releases/download/v#{version}/agent-browser-linux-x64"
      sha256 "${SHA_LINUX_X64}"
    end
    on_arm do
      url "https://github.com/${REPO}/releases/download/v#{version}/agent-browser-linux-arm64"
      sha256 "${SHA_LINUX_ARM64}"
    end
  end

  def install
    bin.install Dir["agent-browser-*"].first => "surfari"
  end

  def caveats
    <<~EOS
      This is the Eidos-AGI Surfari channel (GitHub release binaries), not the
      Homebrew core formula \`agent-browser\` (vercel-labs / npm).

      First-time Chrome for Testing:
        surfari install

      Upgrade:
        brew upgrade surfari
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/surfari --version")
  end
end
EOF

echo "Wrote ${FORMULA} for ${VERSION}"
echo "Review, then: git add Formula/surfari.rb && git commit -m \"surfari ${VERSION}\""
