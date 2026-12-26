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
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.2.0/birdcp_0.2.0_darwin_arm64.tar.gz"
      sha256 "3f3fa8daf35b644c0d8928ad985aa98a2dd7b61a7b7b22e10290947c22163ff1"
    end
    on_intel do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.2.0/birdcp_0.2.0_darwin_amd64.tar.gz"
      sha256 "53080d493795e16a2f6ad13a703579ebbaab78f0371a0dcb63854a54d2f5dc79"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.2.0/birdcp_0.2.0_linux_arm64.tar.gz"
      sha256 "686d96c111b5851b1b401598583efb5b02106b269983923d0d98b86fceea52bf"
    end
    on_intel do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.2.0/birdcp_0.2.0_linux_amd64.tar.gz"
      sha256 "c6e149d464232c4a288394e74708580641ca2bce351394ecc0fa5721906ba4b1"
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
