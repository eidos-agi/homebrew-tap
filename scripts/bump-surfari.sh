#!/usr/bin/env bash
# Bump Formula/surfari.rb to a GitHub release of eidos-agi/surfari.
#
# Usage:
#   ./scripts/bump-surfari.sh              # latest release
#   ./scripts/bump-surfari.sh v0.32.2      # pin tag
#
# Requires: curl, shasum (or sha256sum), gh (only when tag omitted).
# Refreshes LICENSE/NOTICE resource sha256s from main branch of the repo.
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

# Keep tap copies + formula resource digests in sync with main
mkdir -p "${ROOT}/licenses/surfari"
curl -fsSL "https://raw.githubusercontent.com/${REPO}/main/LICENSE" -o "${ROOT}/licenses/surfari/LICENSE"
curl -fsSL "https://raw.githubusercontent.com/${REPO}/main/NOTICE" -o "${ROOT}/licenses/surfari/NOTICE"
SHA_LICENSE="$(sha256_file "${ROOT}/licenses/surfari/LICENSE")"
SHA_NOTICE="$(sha256_file "${ROOT}/licenses/surfari/NOTICE")"

cat > "$FORMULA" <<EOF
class Surfari < Formula
  desc "Eidos-AGI browser automation CLI (Surfari)"
  homepage "https://github.com/${REPO}"
  version "${VERSION}"
  license "Apache-2.0"

  # Prebuilt release assets still use the upstream cargo name agent-browser-*.
  # This formula installs them as \`surfari\` (product name) and ships LICENSE +
  # NOTICE for Apache-2.0 redistribution compliance.
  # See: https://github.com/${REPO}/blob/main/docs/EIDOS_UPGRADE.md
  #      https://github.com/${REPO}/blob/main/NOTICE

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

  # Apache-2.0 §4: redistribute License (+ NOTICE) with Object form.
  resource "license" do
    url "https://raw.githubusercontent.com/${REPO}/main/LICENSE"
    sha256 "${SHA_LICENSE}"
  end

  resource "notice" do
    url "https://raw.githubusercontent.com/${REPO}/main/NOTICE"
    sha256 "${SHA_NOTICE}"
  end

  def install
    bin.install Dir["agent-browser-*"].first => "surfari"

    resource("license").stage do
      doc.install Dir["*"].first => "LICENSE"
    end
    resource("notice").stage do
      doc.install Dir["*"].first => "NOTICE"
    end
  end

  def caveats
    <<~EOS
      License: Apache-2.0 (upstream agent-browser / Vercel Inc.; Eidos packaging)
      LICENSE and NOTICE:
        #{doc}/LICENSE
        #{doc}/NOTICE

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
    assert_predicate doc/"LICENSE", :exist?
    assert_predicate doc/"NOTICE", :exist?
    assert_match "Apache", (doc/"LICENSE").read
    assert_match "Vercel", (doc/"NOTICE").read
  end
end
EOF

echo "Wrote ${FORMULA} for ${VERSION}"
echo "LICENSE sha256=${SHA_LICENSE}"
echo "NOTICE  sha256=${SHA_NOTICE}"
echo "Review, then: git add Formula/surfari.rb licenses/surfari && git commit -m \"surfari ${VERSION}\""
