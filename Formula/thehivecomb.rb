class Thehivecomb < Formula
  desc "Local skill vault gateway"
  homepage "https://github.com/TheAngryPit/TheHiveComb"
  if OS.mac?
    url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.9/thehivecomb-0.1.0-beta.9-darwin-arm64.dmg", using: :nounzip
    sha256 "294372ea8efd52f7d1bbf21cf2bca6066c39d336472c0ff9ce3e44b21af04859"
  else
    url "https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.9/thehivecomb-0.1.0-beta.9-linux-x64.tar.gz"
    sha256 "716a0ba0a5e3ad93e6dc5cff1a906d01049949f3df2ad6b5a0d68058b536ab3f"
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
      libexec.install "thehivecomb-0.1.0-beta.9-darwin-arm64.dmg"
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
        expected_image = "294372ea8efd52f7d1bbf21cf2bca6066c39d336472c0ff9ce3e44b21af04859"
        image = root/"thehivecomb-0.1.0-beta.9-darwin-arm64.dmg"
        raise "TheHiveComb disk image checksum mismatch" if Digest::SHA256.file(image).hexdigest != expected_image

        payload = root/"payload"
        raise "TheHiveComb payload must not be a symlink" if payload.symlink?

        unless payload.directory?
          Dir.mktmpdir("thehivecomb-", root.to_s) do |dir|
            raise "TheHiveComb extraction failed" unless system(ARGV.fetch(1), "x", "-y", "-sns-", "-o#{dir}", image.to_s)
            extracted = Pathname(dir)/"thehivecomb"
            raise "TheHiveComb payload missing" unless extracted.directory? && !extracted.symlink?

            FileUtils.mv extracted, payload
          end
        end

        expected = {
          "bin/comb-gateway"                       => "4df3ad992f31a3249a93df59df094ff1a33af1e2235b86ec8b6bf3adc1df8b57",
          "lib/libcrypto.4.dylib"                  => "0c3bc5aa36eda6444d06aa8d0da4111d3355566ef2dab5f49d21129384eb5d66",
          "lib/libicudata.79.dylib"                => "5baa9af9fe1299d294880d5dfbcc52492e98bf9b7ab657264321c537625d5ac2",
          "lib/libicui18n.79.dylib"                => "20e5a73a9a50adbc738c9931ccb3cbc389cf58a237c3fcf648a2ca4699652eb4",
          "lib/libicuuc.79.dylib"                  => "23c47edf5d8088917ef909ea23b3dab0e756cea2c9937c579af14897206724be",
          "lib/libllhttp.9.5.dylib"                => "013577f6fdc4077cac4beeb6bf61f852dc8b3166f472cae74bb20b0667253810",
          "lib/libsqlite3.dylib"                   => "5f670b16519031e3dd5bfc8363c72e2d0848f9e0afbf3ce06fd1358cc740910c",
          "lib/libyaml-0.2.dylib"                  => "47daeee4c61847c5ea7e2720d95db9e7b315d3775e926d16c3d4a3ca8868ca41",
          "dist/src/native/comb-hook-darwin-arm64" => "54d9bb15f93866dac304a2d78410f89405fc88e3f65dbbe628c7b15df60f402a",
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
        https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.9/THIRD-PARTY-beta.9.md
      Corresponding Linux library sources:
        https://github.com/TheAngryPit/TheHiveComb/releases/download/v0.1.0-beta.9/thehivecomb-0.1.0-beta.9-linux-x64-sources.tar
    EOS
  end

  test do
    assert_equal "0.1.0-beta.9", shell_output("#{bin}/thehivecomb --version").strip
    assert_path_exists libexec/"integrations/hermes/plugin.yaml"
    assert_path_exists libexec/"bin/comb-gateway"
    shell_output("#{libexec}/bin/comb-gateway 2>&1", 2)
    assert_match "thehivecomb", shell_output("#{bin}/thehivecomb --help")
  end
end
