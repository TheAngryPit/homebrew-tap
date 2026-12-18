class Thehivecomb < Formula
  desc "Local skill vault gateway"
  homepage "https://github.com/TheAngryPit/TheHiveComb"
  url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.2/thehivecomb-0.1.0-beta.2-darwin-arm64.tar.gz"
  version "0.1.0-beta.2"
  sha256 "cf2be16aad547284142c7c1564ebaf96f8e52558f6b918e235f55e3386591a70"
  license "MIT"

  depends_on :macos
  depends_on "node@26"
  depends_on arch: :arm64

  def install
    libexec.install Dir["*"]
    (bin/"thehivecomb").write <<~EOS
      #!/bin/sh
      export PATH="#{Formula["node@26"].opt_bin}:$PATH"
      exec node "#{opt_libexec}/dist/src/cli.js" "$@"
    EOS
    chmod 0755, bin/"thehivecomb"
    bin.install_symlink "thehivecomb" => "theangry-skills"
  end

  test do
    assert_match "thehivecomb", shell_output("#{bin}/thehivecomb --help")
  end
end
