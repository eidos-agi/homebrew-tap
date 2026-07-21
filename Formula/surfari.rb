class Surfari < Formula
  desc "Eidos-AGI browser automation CLI (Surfari)"
  homepage "https://github.com/eidos-agi/surfari"
  version "0.32.2"
  license "Apache-2.0"

  # Prebuilt release assets still use the upstream cargo name agent-browser-*.
  # This formula installs them as `surfari` (product name) and ships LICENSE +
  # NOTICE for Apache-2.0 redistribution compliance.
  # See: https://github.com/eidos-agi/surfari/blob/main/docs/EIDOS_UPGRADE.md
  #      https://github.com/eidos-agi/surfari/blob/main/NOTICE

  on_macos do
    on_arm do
      url "https://github.com/eidos-agi/surfari/releases/download/v#{version}/agent-browser-darwin-arm64"
      sha256 "bc66d671426c03e09943e845d589cf36b6c3a62f7b6d5b7fbc23b8c9f920709e"
    end
    on_intel do
      url "https://github.com/eidos-agi/surfari/releases/download/v#{version}/agent-browser-darwin-x64"
      sha256 "9ebe1d3f2751653dbe24b64971c8af516be116a13bb77e871e5e8af263b72439"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/eidos-agi/surfari/releases/download/v#{version}/agent-browser-linux-x64"
      sha256 "e7e771de44b573e7436f277028af06064d6cd5f797020ef42061bd52fc6370bc"
    end
    on_arm do
      url "https://github.com/eidos-agi/surfari/releases/download/v#{version}/agent-browser-linux-arm64"
      sha256 "a0359a416319a71c31530496703c80efac519e0bacf875f825dfd0baa1d82272"
    end
  end

  # Apache-2.0 §4: redistribute License (+ NOTICE) with Object form.
  # Fetched as resources so the install sandbox does not need to chmod tap files.
  resource "license" do
    url "https://raw.githubusercontent.com/eidos-agi/surfari/main/LICENSE"
    sha256 "014bb31e83d5c2e76aea1cc6e82217346ab41362f32cb355ad0f5c10aa0aeaff"
  end

  resource "notice" do
    url "https://raw.githubusercontent.com/eidos-agi/surfari/main/NOTICE"
    sha256 "86bc36bfacd34e9d469581ac04147f49af4ff0325ae6440b32bd8aab2e3ec1a4"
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
      Homebrew core formula `agent-browser` (vercel-labs / npm).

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
