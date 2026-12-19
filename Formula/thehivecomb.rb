class Thehivecomb < Formula
  desc "Local skill vault gateway"
  homepage "https://github.com/TheAngryPit/TheHiveComb"
  if OS.mac?
    url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.4/thehivecomb-0.1.0-beta.4-darwin-arm64.tar.gz"
    sha256 "3887ae98865da016c0056f8d511f07645ac4ca33575818dc8e0b86bf2a841456"
  else
    url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.4/thehivecomb-0.1.0-beta.4-linux-x64.tar.gz"
    sha256 "272e120b64c3e45e49f8e820e4c33da7753bb7a19851d261bdca6fee904ec263"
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
