class Thehivecomb < Formula
  desc "Local skill vault gateway"
  homepage "https://github.com/TheAngryPit/TheHiveComb"
  if OS.mac?
    url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.5/thehivecomb-0.1.0-beta.5-darwin-arm64.tar.gz"
    sha256 "1997e49a91366390646c82b9424824a5e4b0deeb845b8ad4e6c9ff911be946e3"
  else
    url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.5/thehivecomb-0.1.0-beta.5-linux-x64.tar.gz"
    sha256 "d94f2b750ebe11649dc2ca66778aeb8a037a0bed689010af4257425c356259ce"
  end
  license "MIT"

  depends_on "node@26"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    depends_on arch: :x86_64
  end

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
