class Mailcrawl < Formula
  include Language::Python::Virtualenv

  desc "Local mail archive with search, thread reads and a read-only MCP server"
  homepage "https://github.com/TheAngryPit/mailcrawl"
  url "https://github.com/TheAngryPit/mailcrawl/releases/download/v0.1.0/mailcrawl-0.1.0.tar.gz"
  sha256 "8d9e52faf46136e0a0bfefdbecc5cec4a60753a3ce49639a042ce81a068b3c1c"
  license "MIT"

  depends_on "python-setuptools" => :build
  depends_on "python@3.14"

  def install
    virtualenv_install_with_resources
  end

  test do
    config = testpath/"config.toml"
    archive = testpath/"archive"
    output = shell_output(
      "#{bin}/mailcrawl --home #{archive} --config #{config} --json init --account personal --email ada@example.com",
    )
    assert_match '"ok": true', output
    output = shell_output("#{bin}/mailcrawl --home #{archive} --config #{config} --json stats --account personal")
    assert_match '"ok": true', output
  end
end
