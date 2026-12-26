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
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.3.0/birdcp_0.3.0_darwin_arm64.tar.gz"
      sha256 "8f75851895c62faa506b7385f5c882819a083d717f7e76ab611dfe69658645b0"
    end
    on_intel do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.3.0/birdcp_0.3.0_darwin_amd64.tar.gz"
      sha256 "aa2b32223c7fc2a467e0a5880742ef1fd3eff273a0fa9d925c6850051c3e36ef"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.3.0/birdcp_0.3.0_linux_arm64.tar.gz"
      sha256 "de9081c5d9832706a497687194415ef284cb2a6ca65b0454c981cc8cf2f46c4b"
    end
    on_intel do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.3.0/birdcp_0.3.0_linux_amd64.tar.gz"
      sha256 "1b9e0efa834e06cbf8b5072e6393f04aee0fdfb6075ea2e6cc6256b8e1207554"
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
