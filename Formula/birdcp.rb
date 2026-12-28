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
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.8.0/birdcp_0.8.0_darwin_arm64.tar.gz"
      sha256 "dc3f77a9053edfb4b018e34da368de26534d7c935785cd629dd0aef5282914b3"
    end
    on_intel do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.8.0/birdcp_0.8.0_darwin_amd64.tar.gz"
      sha256 "17d1f03c3c23599ddb0d13874b31af138bf1b389ead8a614465f8c241e1c86b7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.8.0/birdcp_0.8.0_linux_arm64.tar.gz"
      sha256 "d5a25debe297a8c77ed7fa50e92fb9c1b77cee39cdd9032a32f546e7b358e2ab"
    end
    on_intel do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.8.0/birdcp_0.8.0_linux_amd64.tar.gz"
      sha256 "39af9d8c8ad003414a0308266eab7130b7d31cbad5685df457852282bf8f45d1"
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
