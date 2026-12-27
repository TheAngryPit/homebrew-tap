class Thehivecomb < Formula
  desc "Local skill vault gateway"
  homepage "https://github.com/TheAngryPit/TheHiveComb"
  if OS.mac?
    url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.7/thehivecomb-0.1.0-beta.7-darwin-arm64.tar.gz"
    sha256 "3f684c4dbb32afb339959890dbc17fd6f39264398b81c84c663acb7e0fd84e1d"
  else
    url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.7/thehivecomb-0.1.0-beta.7-linux-x64.tar.gz"
    sha256 "1286f5e80effa9b33f2519887f2810c22f7f6d40f279f55a329c36726834e784"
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
    assert_equal "0.1.0-beta.7", shell_output("#{bin}/thehivecomb --version").strip
    assert_path_exists libexec/"integrations/hermes/plugin.yaml"
    assert_match "thehivecomb", shell_output("#{bin}/thehivecomb --help")
  end
end
