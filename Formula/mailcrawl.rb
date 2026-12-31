# typed: strict
# frozen_string_literal: true

# Native MailCrawl distribution for Apple silicon.
class Mailcrawl < Formula
  desc "Local mail archive with search and a read-only MCP server, built in Blood"
  homepage "https://github.com/TheAngryPit/mailcrawl"
  url "https://github.com/TheAngryPit/mailcrawl/releases/download/blood-0.11.0/MailCrawl-Blood-arm64.tar.gz"
  version "0.11.0"
  sha256 "62ed4e7ba14954f0d46402356b701a8aeb4a39cc5960e2056a3f540ba2d8dcf5"
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :sequoia

  resource "optional-setup" do
    url "https://github.com/TheAngryPit/mailcrawl/releases/download/blood-0.11.0/MailCrawl-Blood-optional-setup.tar.gz"
    sha256 "4b63fab14bde89c21ae139878252fc5de89c9ce9a669f1b64541b4e8b98fc6cd"
  end

  def install
    libexec.install "bin", "notices"
    (bin/"mailcrawl").write_env_script libexec/"bin/mailcrawl", {}
    bin.install_symlink "mailcrawl" => "mailcrawl-blood"
    (libexec/"optional").install resource("optional-setup")
    (bin/"mailcrawl-embeddings").write <<~EOS
      #!/bin/sh
      if command -v python3.12 >/dev/null 2>&1; then
        interpreter=python3.12
      elif command -v python3 >/dev/null 2>&1; then
        interpreter=python3
      else
        echo "Optional setup needs Python 3. Keyword search is already available." >&2
        exit 2
      fi
      exec "$interpreter" -I -B "#{libexec}/optional/setup-embeddings.py" "$@"
    EOS
    chmod 0755, bin/"mailcrawl-embeddings"
  end

  def caveats
    <<~EOS
      Existing Python archives are not migrated by installation. Keep a backup and check your profile.
      Keyword search is ready. No model was installed.
      For semantic search, run mailcrawl-embeddings status to review the options.
      Optional downloads require approval. MLX-VLM for media needs Python 3.12.
    EOS
  end

  test do
    assert_equal (bin/"mailcrawl").realpath, (bin/"mailcrawl-blood").realpath
    profile = testpath.realpath/".mailcrawl-native"
    profile.mkpath
    (profile/"home").mkpath
    chmod 0700, profile
    chmod 0700, profile/"home"
    mbox = profile/"sample.mbox"
    mbox.write <<~MBOX
      From 1501@example.com Thu Jan 02 10:00:00 +0000 2020
      X-GM-THRID: 1501
      From: Ada <ada@example.com>
      To: Sam <sam@example.com>
      Subject: Synthetic amber bicycle
      Message-ID: <amber-1501@example.com>
      Date: Thu, 02 Jan 2020 10:00:00 +0000
      Content-Type: text/plain; charset=UTF-8

      Synthetic amber bicycle beside the library.
    MBOX
    chmod 0600, mbox
    cli = "#{bin}/mailcrawl --home #{profile}/archive --config #{profile}/settings.toml --json"
    with_env(HOME: (profile/"home").to_s) do
      assert JSON.parse(shell_output("#{cli} init --account personal --email owner@example.com")).fetch("ok")
      import = "#{cli} import mbox #{mbox} --account personal"
      assert_equal 1, JSON.parse(shell_output(import)).fetch("n_new")
      assert_equal 1, JSON.parse(shell_output(import)).fetch("n_dup")
      hits = JSON.parse(shell_output("#{cli} search bicycle --account personal")).fetch("hits")
      assert_equal "Synthetic amber bicycle", hits.first.fetch("subject")
    end
  end
end
