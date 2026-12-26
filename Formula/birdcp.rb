class Birdcp < Formula
  desc "Copy files between your own NetBird devices, like scp"
  homepage "https://github.com/paolomainardi/birdcp"
  license "Apache-2.0"

  # Release builds from the birdcp repository: nothing is compiled here.
  on_macos do
    on_arm do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.1.3/birdcp_0.1.3_darwin_arm64.tar.gz"
      sha256 "34d238f20823e469184600451bb6d131839e6f0cb5c8fe615dc11c94703d4789"
    end
    on_intel do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.1.3/birdcp_0.1.3_darwin_amd64.tar.gz"
      sha256 "e51888af3b7e0bd8e764eee916263723fbe57926c5b22ae292ded206e7ceb71a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.1.3/birdcp_0.1.3_linux_arm64.tar.gz"
      sha256 "76dddfddb2cb08ca37a7670b309a81440f88110da67f1fc8a9e257469ef66702"
    end
    on_intel do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.1.3/birdcp_0.1.3_linux_amd64.tar.gz"
      sha256 "efeaa78d729548d494cdf4033b069476fe39fe373113f981c8de34b7920a05d9"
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
