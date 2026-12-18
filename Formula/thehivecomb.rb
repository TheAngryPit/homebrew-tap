class Thehivecomb < Formula
  desc "Local skill vault gateway"
  homepage "https://github.com/TheAngryPit/TheHiveComb"
  url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.2/thehivecomb-0.1.0-beta.2-darwin-arm64.tar.gz"
  version "0.1.0-beta.2"
  sha256 "3d96943529cdcd151ea2bbb1d020cdd160f2002228f399e772129c65ed6d290e"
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
