class Silice < Formula
  desc "Cut, join and convert video and audio on Apple Silicon"
  homepage "https://github.com/midudev/homebrew-tap#silice"
  url "https://github.com/midudev/homebrew-tap/releases/download/silice-v0.40.0/silice-0.40.0-macos-arm64.tar.gz"
  version "0.40.0"
  sha256 "c5ff76b3390546bfdba703de00f2b1d290f7386526c45a7ebb6923c586d4ddb2"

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
