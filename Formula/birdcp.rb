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
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.4.0/birdcp_0.4.0_darwin_arm64.tar.gz"
      sha256 "e1d8c28a63e784ff634ef53f05c1f18890cdb9e079c3862f2641c9fded1c5009"
    end
    on_intel do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.4.0/birdcp_0.4.0_darwin_amd64.tar.gz"
      sha256 "2c3819737dc970307b43e991b63657f205d7a5c54b288063b096961899d7d202"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.4.0/birdcp_0.4.0_linux_arm64.tar.gz"
      sha256 "6a77818057965a94b65f2e8f3144d50644a18a952205d81c77c927c9c8ff5b7a"
    end
    on_intel do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.4.0/birdcp_0.4.0_linux_amd64.tar.gz"
      sha256 "bf6f7f7d57e89d37fce27518bd9ca411af31720162bd27673e4699358211448e"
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
