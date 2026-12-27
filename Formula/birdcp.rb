class Birdcp < Formula
  desc "Send files and sync folders between your own NetBird devices"
  homepage "https://github.com/paolomainardi/birdcp"
  license "Apache-2.0"

  # `birdcp sync` runs it.
  depends_on "syncthing"

  # Release builds from the birdcp repository: nothing is compiled here.
  # provenance: .github/workflows/release.yml
  on_macos do
    on_arm do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.6.0/birdcp_0.6.0_darwin_arm64.tar.gz"
      sha256 "1dbb03a7f03603577cd2d8b63223ee498418b6433dae9643de5b0b2dfb129a0d"
    end
    on_intel do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.6.0/birdcp_0.6.0_darwin_amd64.tar.gz"
      sha256 "fa2e16e163fb0d64e5726c3712f2baf9995d96f8440478a34930eede3985edb1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.6.0/birdcp_0.6.0_linux_arm64.tar.gz"
      sha256 "56d916279d9351b4bab9c5af50c5a47b7e7ee9688676f85cb8c773f7a518140c"
    end
    on_intel do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.6.0/birdcp_0.6.0_linux_amd64.tar.gz"
      sha256 "aa711e749a79f94a0226b9b3c324866c15423527b87769b846471e3b442a1aa6"
    end
  end

  def install
    bin.install "birdcp"
    generate_completions_from_executable(bin/"birdcp", "completion")
  end

  def caveats
    <<~EOS
      Set up birdcp on each of your devices, once:

        birdcp login
        birdcp service install

      After an upgrade, run `birdcp service install` again to restart the
      background service with the new version. Before uninstalling the
      formula, run `birdcp service uninstall`.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/birdcp version")
    assert_match "name: birdcp", shell_output("#{bin}/birdcp skill")
    # Without NetBird and a sign-in, a copy must fail with a clear message.
    (testpath/"notes.txt").write "hello"
    assert_match "birdcp login", shell_output("#{bin}/birdcp notes.txt desktop: 2>&1", 1)
  end
end
