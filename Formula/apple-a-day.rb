class AppleADay < Formula
  include Language::Python::Virtualenv

  desc "Agent-native Mac health toolkit — keeps the doctor away"
  homepage "https://github.com/eidos-agi/apple-a-day"
  url "https://files.pythonhosted.org/packages/source/a/apple-a-day/apple_a_day-0.2.0.tar.gz"
  sha256 "6594b3ba257bc9cd1b062f364e2049ef7cb6cec471feb80138f9b8cd7b19aab4"
  license "MIT"

  depends_on "python@3.12"

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match "apple-a-day", shell_output("#{bin}/aad --version")
    output = shell_output("#{bin}/aad schema")
    assert_match "crash_loops", output
  end
end
