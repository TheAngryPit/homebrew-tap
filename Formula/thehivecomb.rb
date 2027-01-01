class Thehivecomb < Formula
  desc "Local skill vault gateway"
  homepage "https://github.com/TheAngryPit/TheHiveComb"
  if OS.mac?
    url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.9.3/thehivecomb-0.1.0-beta.9.3-darwin-arm64.dmg", using: :nounzip
    version "0.1.0-beta.9.3"
    sha256 "65e9f23c37946938a79c03c5835c701ed23edaea33677ec964a8c73cc5355e7a"
  else
    url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.9.3/thehivecomb-0.1.0-beta.9.3-linux-x64.tar.gz"
    version "0.1.0-beta.9.3"
    sha256 "e4b1e8e409cc0827853d53151c645da0386554d5213a453f5a94d466ee014fb3"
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
      libexec.install "thehivecomb-0.1.0-beta.9.3-darwin-arm64.dmg"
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
        expected_image = "65e9f23c37946938a79c03c5835c701ed23edaea33677ec964a8c73cc5355e7a"
        image = root/"thehivecomb-0.1.0-beta.9.3-darwin-arm64.dmg"
        raise "TheHiveComb disk image checksum mismatch" if Digest::SHA256.file(image).hexdigest != expected_image

        payload = root/"payload"
        raise "TheHiveComb payload must not be a symlink" if payload.symlink?

        unless payload.directory?
          Dir.mktmpdir("thehivecomb-", root.to_s) do |dir|
            raise "TheHiveComb extraction failed" unless system(ARGV.fetch(1), "x", "-y", "-sns-", "-o#{dir}", image.to_s)
            volume = Pathname(dir)/"TheHiveComb"
            raise "Unexpected TheHiveComb volume link" if volume.symlink?

            extracted = volume/"thehivecomb"
            extracted = Pathname(dir)/"thehivecomb" unless extracted.directory?
            raise "TheHiveComb payload missing" unless extracted.directory? && !extracted.symlink?

            FileUtils.mv extracted, payload
          end
        end

        expected = {
          "bin/comb-gateway"                       => "c3b1d6b671594986a55e0e20a3c4f317bed237888debed114e99de13bc638a74",
          "lib/libcrypto.4.dylib"                  => "069f0217ea5d7162e7ae0e007985d939e502752dd256af758a70bf0bf187a11d",
          "lib/libicudata.79.dylib"                => "46c0748b1c79f3dc2de51b541524512e22597e81e64bc6a162484763003e4d44",
          "lib/libicui18n.79.dylib"                => "dbd6aad90cb504d62d0345d0c0c747136208a779c7e0b6f5a4f8cf2904cb2cc5",
          "lib/libicuuc.79.dylib"                  => "6d6554e75ac926f0caa6185111dad1b42da97a3cf1fc40f061979381f1340fd3",
          "lib/libllhttp.9.5.dylib"                => "e551038ec1077ff9d1f497ced0c6549374c9adf90837c1677d015d99b4679a07",
          "lib/libsqlite3.dylib"                   => "96501b30a99d6329b47d78a0db24c90cb62c18cb2b9f1cd801ce6450bfff6f27",
          "lib/libyaml-0.2.dylib"                  => "df0bbccec176f328774c3c04430b55f65abb40af88ab19d311a7dd7631e3cdb4",
          "dist/src/native/comb-hook-darwin-arm64" => "b3cd345511a5b35a8169950b9c383e3e60bf22eaeb505c96bc40b65a04537cd4",
        }
        expected.each do |name, digest|
          file = payload/name
          raise "TheHiveComb native file checksum mismatch for #{name}" unless file.file? && !file.symlink? &&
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
        https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.9.3/THIRD-PARTY-beta.9.3.md
      Corresponding Linux library sources:
        https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.9.3/thehivecomb-0.1.0-beta.9.3-linux-x64-sources.tar
    EOS
  end

  test do
    assert_equal "0.1.0-beta.9.3", shell_output("#{bin}/thehivecomb --version").strip
    assert_path_exists libexec/"integrations/hermes/plugin.yaml"
    assert_path_exists libexec/"bin/comb-gateway"
    assert_path_exists libexec/"integrations/pi/roam-stdio.mjs"
    assert_path_exists libexec/"integrations/pi/roam-vault.mjs"
    assert_path_exists libexec/"integrations/pi/roam/worker.ts"
    assert_path_exists libexec/"integrations/pi/roam/binding.mjs"
    assert_path_exists libexec/"integrations/pi/roam/tools.mjs"
    shell_output("#{libexec}/bin/comb-gateway 2>&1", 2)
    assert_match "thehivecomb", shell_output("#{bin}/thehivecomb --help")
  end
end
