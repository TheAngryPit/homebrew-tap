class Thehivecomb < Formula
  desc "Local skill vault gateway"
  homepage "https://github.com/TheAngryPit/TheHiveComb"
  if OS.mac?
    url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.8/thehivecomb-0.1.0-beta.8-darwin-arm64.dmg", using: :nounzip
    sha256 "afbb69f34aa167d065b7be44b8f9948b73e0577aa9ff46053d6e86c1446104be"
  else
    url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.8/thehivecomb-0.1.0-beta.8-linux-x64.tar.gz"
    sha256 "a9a9db572b4e8beaeec916d8c730274de1a029238cdb8f66b53a896d2ffdb597"
  end
  license "MIT"

  depends_on "node@26"

  on_macos do
    depends_on arch: :arm64
    depends_on "sevenzip"
  end

  on_linux do
    depends_on arch: :x86_64
  end

  def install
    if OS.mac?
      libexec.install "thehivecomb-0.1.0-beta.8-darwin-arm64.dmg"
    else
      root = File.directory?("thehivecomb/bin") ? "thehivecomb" : "."
      cd root do
        libexec.install Dir["*"]
      end
    end
    (bin/"thehivecomb").write <<~EOS
      #!/bin/sh
      export PATH="#{formula_opt_bin("node@26")}:$PATH"
      exec node "#{opt_libexec}/dist/src/cli.js" "$@"
    EOS
    chmod 0755, bin/"thehivecomb"
    bin.install_symlink "thehivecomb" => "theangry-skills"
  end

  post_install_steps do
    on_macos do
      run "/usr/bin/ruby", args: ["-e", <<~'RUBY', "{{prefix}}/libexec", "{{HOMEBREW_PREFIX}}/opt/sevenzip/bin/7zz"]
        require "digest"
        require "fileutils"
        require "pathname"
        require "tmpdir"
        root = Pathname(ARGV.fetch(0))
        expected_image = "afbb69f34aa167d065b7be44b8f9948b73e0577aa9ff46053d6e86c1446104be"
        image = root/"thehivecomb-0.1.0-beta.8-darwin-arm64.dmg"
        raise "TheHiveComb disk image checksum mismatch" if Digest::SHA256.file(image).hexdigest != expected_image

        payload = root/"payload"
        raise "TheHiveComb payload must not be a symlink" if payload.symlink?

        unless payload.directory?
          Dir.mktmpdir("thehivecomb-", root.to_s) do |dir|
            raise "TheHiveComb extraction failed" unless system(ARGV.fetch(1), "x", "-y", "-sns-", "-o#{dir}", image.to_s)
            extracted = Pathname(dir)/"TheHiveComb Beta 8/thehivecomb"
            raise "TheHiveComb payload missing" unless extracted.directory? && !extracted.symlink?

            FileUtils.mv extracted, payload
          end
        end

        expected = {
          "bin/comb-gateway"                       => "6451225a2d476ebf07d2fedcd6d3e5c574ac18a0b8bec1c8cca1ff6e87972476",
          "lib/libcrypto.4.dylib"                  => "420d80a97e93575a3074de43b84cd20eb9bb54f94a60832cc346a9e17edb7c4e",
          "lib/libicudata.79.dylib"                => "0f07bffc8885f37f0f8a7c14abfd264f984005efa5b4f87d292c629068691a7e",
          "lib/libicui18n.79.dylib"                => "a5c37a4b6fffae88c716f3196271a268ff6946ba6f5c8988480f4c88b84b7667",
          "lib/libicuuc.79.dylib"                  => "9df878fc7d45db0f6bcbf589b5f30634456abac40cce8235451354a119780463",
          "lib/libllhttp.9.5.dylib"                => "21dc636eb01a6f2cdc39eadcd34154bd2207d2fee79f10839251053f1e601567",
          "lib/libsqlite3.dylib"                   => "8d3bcd93de3b6a2fd8c026a4e54fbf26e36c6642827d603279d196d4bd837bc3",
          "lib/libyaml-0.2.dylib"                  => "841df7bba14b8e4989012167915a7665702f667126da3caa24d6b909808c8917",
          "dist/src/native/comb-hook-darwin-arm64" => "c99238aef7df07250ce6785609c12ed9b51bdd835dc12b3554373845a8477dfe",
        }
        expected.each do |name, digest|
          file = payload/name
          raise "TheHiveComb native file checksum mismatch" unless file.file? && !file.symlink? &&
                                                                   Digest::SHA256.file(file).hexdigest == digest

          raise "TheHiveComb signature verification failed" unless system("/usr/bin/codesign", "--verify", "--strict", file.to_s)
        end
        payload.children.each do |item|
          link = root/item.basename
          target = Pathname("payload")/item.basename
          if link.symlink?
            raise "TheHiveComb compatibility link changed" if link.readlink != target
          elsif link.exist?
            raise "TheHiveComb compatibility path already exists"
          else
            File.symlink target, link
          end
        end
      RUBY
    end
  end

  def caveats
    <<~EOS
      Third-party notices:
        https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.8/THIRD-PARTY-beta.8.md
      Corresponding Linux library sources:
        https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.8/thehivecomb-0.1.0-beta.8-linux-x64-sources.tar
    EOS
  end

  test do
    assert_equal "0.1.0-beta.8", shell_output("#{bin}/thehivecomb --version").strip
    assert_path_exists libexec/"integrations/hermes/plugin.yaml"
    assert_path_exists libexec/"bin/comb-gateway"
    shell_output("#{libexec}/bin/comb-gateway 2>&1", 2)
    assert_match "thehivecomb", shell_output("#{bin}/thehivecomb --help")
  end
end
