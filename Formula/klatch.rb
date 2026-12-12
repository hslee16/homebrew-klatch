class Klatch < Formula
  desc "Substrate for agent rooms: claims, asks, a board and a durable encrypted log"
  homepage "https://github.com/hslee16/klatch"
  license "MIT"

  # An early pre-release: no outside security review, not for sensitive data.
  # Each archive holds the binary, LICENSE and THIRD-PARTY-LICENSES.txt, and is built by the release workflow of
  # hslee16/klatch (verify with `gh attestation verify`; see SECURITY.md in that repository).
  on_macos do
    on_arm do
      url "https://github.com/hslee16/klatch/releases/download/v0.2.0a3/klatch-0.2.0-alpha.3-aarch64-apple-darwin.tar.gz"
      sha256 "15e7eccd8e53024c3783a614c852b9805c6ce6db8ad2597c650a9e27218f16a7"
    end
    on_intel do
      url "https://github.com/hslee16/klatch/releases/download/v0.2.0a3/klatch-0.2.0-alpha.3-x86_64-apple-darwin.tar.gz"
      sha256 "f58b92a8bd79d40c5b7d638ebbe8e6ffd4b755f36833191f685ed11d68af79d8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/hslee16/klatch/releases/download/v0.2.0a3/klatch-0.2.0-alpha.3-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "e2f6e5d23224a6b30bb42cc3683cff8378ee3f7fbcd0850d8e2363faab365bb4"
    end
    on_intel do
      url "https://github.com/hslee16/klatch/releases/download/v0.2.0a3/klatch-0.2.0-alpha.3-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "9a2fd24cc42147294e7804def8b1b6d13daf03e426f07a884d5c688721421a6c"
    end
  end

  def install
    bin.install "klatch", "klatch-server"
    doc.install "LICENSE", "THIRD-PARTY-LICENSES.txt"
  end

  test do
    assert_match "klatch #{version}", shell_output("#{bin}/klatch --version")
    assert_match "usage: klatch-server", shell_output("#{bin}/klatch-server --help")
    # a whole round trip in a throwaway store: the key goes in a directory under the test home
    ENV["KLATCH_HOME"] = testpath/"home"
    ENV["KLATCH_KEY_DIR"] = testpath/"keys"
    ENV["KLATCH_NAME"] = "brew-test"
    system bin/"klatch", "join", "lobby"
    system bin/"klatch", "post", "lobby", "hello from brew test"
    # a member never sees its own posts, so read as a second member
    ENV["KLATCH_NAME"] = "brew-reader"
    system bin/"klatch", "join", "lobby"
    assert_match "hello from brew test", shell_output("#{bin}/klatch read lobby --peek")
  end
end
