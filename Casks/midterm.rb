cask "midterm" do
  version "0.3.0"
  sha256 "5c22dc690ac04f0713a8a23071340bab1092cd0c4012a6aeda5cd942c366e95e"

  url "https://github.com/midudev/midterm/releases/download/v#{version}/Midterm-#{version}-macos-arm64.zip"
  name "Midterm"
  desc "Minimal, fast terminal built for coding with AI agents"
  homepage "https://github.com/midudev/midterm"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :golden_gate

  app "Midterm.app"
  binary "#{appdir}/Midterm.app/Contents/MacOS/midterm"

  zap trash: [
    "~/.config/midterm",
    "~/Library/Application Support/midterm",
    "~/Library/Caches/dev.midu.midterm",
    "~/Library/HTTPStorages/dev.midu.midterm",
    "~/Library/HTTPStorages/dev.midu.midterm.binarycookies",
    "~/Library/Preferences/dev.midu.midterm.plist",
    "~/Library/WebKit/dev.midu.midterm",
  ]
end
