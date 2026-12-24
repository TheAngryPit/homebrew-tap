class Thehivecomb < Formula
  desc "Local skill vault gateway"
  homepage "https://github.com/TheAngryPit/TheHiveComb"
  if OS.mac?
    url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.6/thehivecomb-0.1.0-beta.6-darwin-arm64.tar.gz"
    sha256 "954baff21d7ac585b963059967d5bd4a726683b32d44c5ecdd20fca82bccf4be"
  else
    url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.6/thehivecomb-0.1.0-beta.6-linux-x64.tar.gz"
    sha256 "10e7f0b85a1d42c2ca20d9606f16efe0bd4f51d28b5cfaa508c2c198f19594ec"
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
