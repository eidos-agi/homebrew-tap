class SpaceHog < Formula
  include Language::Python::Virtualenv

  desc "Agent-native disk space reclamation for macOS"
  homepage "https://github.com/eidos-agi/space-hog"
  url "https://files.pythonhosted.org/packages/source/s/space-hog/space_hog-0.5.0.tar.gz"
  sha256 "24fd5210e4f06f6f00431ef3feae044af1bf2e65a4e157049c8754127012b15e"
  license "MIT"

  depends_on "python@3.12"

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match "space-hog", shell_output("#{bin}/space-hog --help")
  end
end
