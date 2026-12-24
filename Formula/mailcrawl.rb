class Mailcrawl < Formula
  include Language::Python::Virtualenv

  desc "Local mail archive with search, thread reads and a read-only MCP server"
  homepage "https://github.com/TheAngryPit/mailcrawl"
  url "https://github.com/TheAngryPit/mailcrawl/releases/download/v0.2.3/mailcrawl-0.2.3.tar.gz"
  sha256 "99024d2cd9ea871ccee65f0dc2cea2593f9b293b2b137d08dffa2ae6791e0b4a"
  license "MIT"

  depends_on "python-setuptools" => :build
  depends_on "python@3.14"

  def install
    virtualenv_install_with_resources
  end

  test do
    cli = "#{bin}/mailcrawl --home #{testpath}/archive --config #{testpath}/config.toml --json"
    assert JSON.parse(shell_output("#{cli} init --account sample --email sam@example.com")).fetch("ok")
    (testpath/"sample.mbox").write <<~MBOX
      From 1767225600000000001@xxx Thu Jan 01 09:00:00 +0000 2026
      From: Ada <ada@example.com>
      To: Sam <sam@example.com>
      Subject: Final version
      Date: Thu, 01 Jan 2026 09:00:00 +0000
      Message-ID: <proof@example.com>

      Use proposal-v7.pdf for the print run.
    MBOX

    import = "#{cli} import mbox sample.mbox --account sample"
    assert_equal 1, JSON.parse(shell_output(import)).fetch("n_new")
    hits = JSON.parse(shell_output("#{cli} search --account sample 'print run'")).fetch("hits")
    assert_equal 1, hits.length
    assert_match "proposal-v7.pdf", hits.first.fetch("snippet")
    repeat = JSON.parse(shell_output(import))
    assert_equal 0, repeat.fetch("n_new")
    assert_equal 1, repeat.fetch("n_dup")
    assert JSON.parse(shell_output("#{cli} stats --account sample")).fetch("ok")
  end
end
