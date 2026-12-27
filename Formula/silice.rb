class Silice < Formula
  desc "Cut, join and convert video and audio on Apple Silicon"
  homepage "https://github.com/midudev/homebrew-tap#silice"
  url "https://github.com/midudev/homebrew-tap/releases/download/silice-v0.38.3/silice-0.38.3-macos-arm64.tar.gz"
  version "0.38.3"
  sha256 "742a1a132ee91cacac01b1c8d5d5c6cc2c0452c6d843ce25e9804f719afba222"

  livecheck do
    url :stable
    regex(/^silice-v(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  depends_on arch: :arm64
  depends_on macos: :tahoe

  def install
    bin.install "silice"
    doc.install "THIRD_PARTY_NOTICES.md"
  end

  test do
    assert_equal "silice #{version}", shell_output("#{bin}/silice -version").strip

    system bin/"silice", "-v", "error", "-f", "lavfi", "-i", "color=c=black:s=64x48:d=1", "-frames:v", "1", "test.png"
    output = shell_output("#{bin}/silice probe -v error -show_entries stream=width,height -of csv=p=0 test.png")
    assert_equal "64,48", output.strip
  end
end
