cask "midterm" do
  version "0.2.0"
  sha256 "60acf56ff8a1d7b2e8b8c406fac490b6bf675c57316e1a19147eedcccb162e6f"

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
