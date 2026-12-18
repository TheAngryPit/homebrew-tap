class Thehivecomb < Formula
  desc "Local skill vault gateway"
  homepage "https://github.com/TheAngryPit/TheHiveComb"
  url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.3/thehivecomb-0.1.0-beta.3-darwin-arm64.tar.gz"
  sha256 "b5992ec1a0b07f5f11aa936faec27583623ba9e430efca8514b8d8169fe391db"
  license "MIT"

  depends_on arch: :arm64
  depends_on :macos
  depends_on "node@26"

  def install
    libexec.install Dir["*"]
    (bin/"thehivecomb").write <<~EOS
      #!/bin/sh
      export PATH="#{formula_opt_bin("node@26")}:$PATH"
      exec node "#{opt_libexec}/dist/src/cli.js" "$@"
    EOS
    chmod 0755, bin/"thehivecomb"
    bin.install_symlink "thehivecomb" => "theangry-skills"
  end

  test do
    assert_match "thehivecomb", shell_output("#{bin}/thehivecomb --help")
  end
end
