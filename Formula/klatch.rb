class Klatch < Formula
  desc "Substrate for agent rooms: claims, asks, a board and a durable encrypted log"
  homepage "https://github.com/hslee16/klatch"
  license "MIT"

  # An early pre-release: no outside security review, not for sensitive data.
  # Each archive holds the binary, LICENSE and THIRD-PARTY-LICENSES.txt, and is built by the release workflow of
  # hslee16/klatch (verify with `gh attestation verify`; see SECURITY.md in that repository).
  on_macos do
    on_arm do
      url "https://github.com/hslee16/klatch/releases/download/v0.2.0a4/klatch-0.2.0-alpha.4-aarch64-apple-darwin.tar.gz"
      sha256 "39112fc9b80cb0169ef789b953f020ae87f882c384a21ff45b4c76d671c62268"
    end
    on_intel do
      url "https://github.com/hslee16/klatch/releases/download/v0.2.0a4/klatch-0.2.0-alpha.4-x86_64-apple-darwin.tar.gz"
      sha256 "fbf659523d7309826d51b52c6478229d6abf573dabe1d5f0826b740e5f0aa6fa"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/hslee16/klatch/releases/download/v0.2.0a4/klatch-0.2.0-alpha.4-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "208ae899e0243ff199dc9fa5fdbe3b87ccd47e038bc4d06b46177c3d48f1f472"
    end
    on_intel do
      url "https://github.com/hslee16/klatch/releases/download/v0.2.0a4/klatch-0.2.0-alpha.4-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "bc32f75759dc91c114c52327d294ab3d9a0fd7924f0fa6b9d734ee929182006c"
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
