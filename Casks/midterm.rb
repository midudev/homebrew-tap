cask "midterm" do
  version "0.4.0"
  sha256 "00ecc7eeda1212515e62b58706ef14344fe62476aa1016bedb5dbb1cb1194c01"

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
