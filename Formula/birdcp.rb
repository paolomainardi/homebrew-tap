class Birdcp < Formula
  desc "Copy files between your own NetBird devices, like scp"
  homepage "https://github.com/paolomainardi/birdcp"
  license "Apache-2.0"

  # Release builds from the birdcp repository: nothing is compiled here.
  on_macos do
    on_arm do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.1.1/birdcp_0.1.1_darwin_arm64.tar.gz"
      sha256 "17dcaf0d8a9490a49e2a1e8d7e7b29cf3ff34af2ce1ad207ac1d631b3cc38929"
    end
    on_intel do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.1.1/birdcp_0.1.1_darwin_amd64.tar.gz"
      sha256 "40b9254d99ccae2edd8b60815a93a12bf00e671fd4d72a7ceb2730130b5431ef"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.1.1/birdcp_0.1.1_linux_arm64.tar.gz"
      sha256 "5582517197ad095a0fb50777e2690319a12b06287726b6c4819c4a34d0ea3c8c"
    end
    on_intel do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.1.1/birdcp_0.1.1_linux_amd64.tar.gz"
      sha256 "1096a095fcf36515d9beeaabade9aaee17a9d2c5976b698a39362bcab138be80"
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
