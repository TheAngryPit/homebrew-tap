class Thehivecomb < Formula
  desc "Local skill vault gateway"
  homepage "https://github.com/TheAngryPit/TheHiveComb"
  if OS.mac?
    url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.9.2/thehivecomb-0.1.0-beta.9.2-darwin-arm64.dmg", using: :nounzip
    version "0.1.0-beta.9.2"
    sha256 "385e597b4b1952752b00404223febc74095ac11e5bd9ee13f37fd787b6e8ae16"
  else
    url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.9.2/thehivecomb-0.1.0-beta.9.2-linux-x64.tar.gz"
    version "0.1.0-beta.9.2"
    sha256 "9becea328a97fba173ee83634e597e885833495be3d4121fe66a7aae5a227615"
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
      libexec.install "thehivecomb-0.1.0-beta.9.2-darwin-arm64.dmg"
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
        expected_image = "385e597b4b1952752b00404223febc74095ac11e5bd9ee13f37fd787b6e8ae16"
        image = root/"thehivecomb-0.1.0-beta.9.2-darwin-arm64.dmg"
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
          "bin/comb-gateway"                       => "012b97adc93b6785cd37f6211704b61e0918125789609d15709ad6e7abd62078",
          "lib/libcrypto.4.dylib"                  => "c22eb50399712516f4964ccf378ce8294ae609918b10422322b090365b5203e6",
          "lib/libicudata.79.dylib"                => "0f20928ccda95b7b3e497ef1c4ad507d93f0d1e27046784ace1bfb3eb3fb6a4d",
          "lib/libicui18n.79.dylib"                => "c528f8c88f6b5c4a8d763d994d2b3540f75cce2a8566afd7824831ab522b0dde",
          "lib/libicuuc.79.dylib"                  => "5314ac18743ba6351ac7088c8ebd9bd6d214cd5e8cf80f52018820e410e6cdc6",
          "lib/libllhttp.9.5.dylib"                => "5d8ade02a7017fe59d639b0c939bb1da1f4ed30393722d8cd19971711986771a",
          "lib/libsqlite3.dylib"                   => "6fb49f6ec407855525508e4965697acdb7f507203e9458e67c2e1abe165debd2",
          "lib/libyaml-0.2.dylib"                  => "4a3fffc9c893386f691616c9f2ae1d77ad3a836750032fb7e06c8ee92706d777",
          "dist/src/native/comb-hook-darwin-arm64" => "314bd599ff31beeb0b6680025499e6d4881f82fe5425b2dc34c7b2d706826103",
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
        https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.9.2/THIRD-PARTY-beta.9.2.md
      Corresponding Linux library sources:
        https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.9.2/thehivecomb-0.1.0-beta.9.2-linux-x64-sources.tar
    EOS
  end

  test do
    assert_equal "0.1.0-beta.9.2", shell_output("#{bin}/thehivecomb --version").strip
    assert_path_exists libexec/"integrations/hermes/plugin.yaml"
    assert_path_exists libexec/"bin/comb-gateway"
    assert_path_exists libexec/"integrations/pi/roam-stdio.mjs"
    shell_output("#{libexec}/bin/comb-gateway 2>&1", 2)
    assert_match "thehivecomb", shell_output("#{bin}/thehivecomb --help")
  end
end
