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
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.5.0/birdcp_0.5.0_darwin_arm64.tar.gz"
      sha256 "2eae356bdee8a7c615e7e61d5ae3b4098a34055309d0ca4eebb05fffba764e81"
    end
    on_intel do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.5.0/birdcp_0.5.0_darwin_amd64.tar.gz"
      sha256 "4c16b08459789c9b1764a2e7d773638ecc4e697b67acf9a7096936f8233a0aa2"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.5.0/birdcp_0.5.0_linux_arm64.tar.gz"
      sha256 "ce64a1c916a1fa0592a3eceeff254611c197b89a962924c990f7857342ae4144"
    end
    on_intel do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.5.0/birdcp_0.5.0_linux_amd64.tar.gz"
      sha256 "d465943802b101c0a907b2b04d9c74d0725f7355f7cb0392338ce839eb0ffc22"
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
