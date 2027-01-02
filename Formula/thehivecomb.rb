class Thehivecomb < Formula
  desc "Local skill vault gateway"
  homepage "https://github.com/TheAngryPit/TheHiveComb"
  if OS.mac?
    url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.9.4/thehivecomb-0.1.0-beta.9.4-darwin-arm64.dmg", using: :nounzip
    version "0.1.0-beta.9.4"
    sha256 "500b70852918b93eafd3cded9ce03fe03fccfbbbb9eadbafacd9f14cde8c67d2"
  else
    url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.9.4/thehivecomb-0.1.0-beta.9.4-linux-x64.tar.gz"
    version "0.1.0-beta.9.4"
    sha256 "6f7a9a2c08f33f95c2cb9ef2d6351d441ef081a445bb34f97111c8cba9b6a72e"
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
      libexec.install "thehivecomb-0.1.0-beta.9.4-darwin-arm64.dmg"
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
        expected_image = "500b70852918b93eafd3cded9ce03fe03fccfbbbb9eadbafacd9f14cde8c67d2"
        image = root/"thehivecomb-0.1.0-beta.9.4-darwin-arm64.dmg"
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
          "bin/comb-gateway"                       => "7c069ac09aa171d9f7a1ec4db5b38d6407a09d3de1f9ea1fd9c31bef78d06540",
          "lib/libcrypto.4.dylib"                  => "ab43ed7c988941bd4709d2bc1ce40e482bc22ce2c172e5165fd50f7354235455",
          "lib/libicudata.79.dylib"                => "256954de47198c716789520a794801b54aa1b7addb86ec11167ff51d7ffc4a2a",
          "lib/libicui18n.79.dylib"                => "819093fce3bdfc03d418612dc7c9bef1533747c7df4bf16b70dd0ba7765f9f03",
          "lib/libicuuc.79.dylib"                  => "b33cb967d7e8b0f62141a001ba413a79cf11962ec7f24a1061c75ab24bb17c0c",
          "lib/libllhttp.9.5.dylib"                => "a88ab50342a59a65f345b6decf478aced8b625303b5114934cb42596a6d40af7",
          "lib/libsqlite3.dylib"                   => "281bcbdeb79c61df3155722836e35aad881debe47054bf9f9c04677258dbb08b",
          "lib/libyaml-0.2.dylib"                  => "677a07452b0db33ecc3bfb4f7506643108024848eb14ce1ac5870f9d018f1309",
          "dist/src/native/comb-hook-darwin-arm64" => "1db54095cb44ce3f4f86f04b63a2728a55771d2a96e2be3680bdb817621369b5",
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
        https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.9.4/THIRD-PARTY-beta.9.4.md
      Corresponding Linux library sources:
        https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.9.4/thehivecomb-0.1.0-beta.9.4-linux-x64-sources.tar
    EOS
  end

  test do
    assert_equal "0.1.0-beta.9.4", shell_output("#{bin}/thehivecomb --version").strip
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
