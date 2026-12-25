class Birdcp < Formula
  desc "Copy files between your own NetBird devices, like scp"
  homepage "https://github.com/paolomainardi/birdcp"
  license "Apache-2.0"

  # Release builds from the birdcp repository: nothing is compiled here.
  on_macos do
    on_arm do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.1.2/birdcp_0.1.2_darwin_arm64.tar.gz"
      sha256 "f957d6ff5e1b5acd2dc2563a9c0ffd8145ff537cca2ab6bed0e1866125924901"
    end
    on_intel do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.1.2/birdcp_0.1.2_darwin_amd64.tar.gz"
      sha256 "8c8aabb61362f82a247332e0acb2d32a23a511d7837386381b4e4bb0ff8ba12a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.1.2/birdcp_0.1.2_linux_arm64.tar.gz"
      sha256 "d173950b76cdb944e28974bc9db0bdfbe454fa7d583b5da4a2b9e0dc73522ddd"
    end
    on_intel do
      url "https://github.com/paolomainardi/birdcp/releases/download/v0.1.2/birdcp_0.1.2_linux_amd64.tar.gz"
      sha256 "c67216b6fd0ccb1fd6a2f508be79bda928fe28d66bfdf0ab9533f0b90427285c"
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

      After an upgrade from 0.1.2 or earlier, run `birdcp service install`
      again. Later versions restart the background service by themselves.
      Before uninstalling the formula, run `birdcp service uninstall`.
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
