cask "midulive" do
  arch arm: "arm64", intel: "x86_64"

  version "0.5.1"
  sha256 arm:   "3cc67bf426662069eb5ea386dfdb0e22d39f1f56cb36bc32aee907a985912a55",
         intel: "f70f913d974483a9f0ff4f652456ea975d54c08ae3ab23fc72b5761d7ca328c3"

  on_intel do
    caveats "Midulive for Intel Macs is a beta: record a test before going live."
  end

  url "https://github.com/midudev/midulive/releases/download/v#{version}/Midulive-#{version}-macos-#{arch}.zip"
  name "Midulive"
  desc "Live streaming and recording studio"
  homepage "https://midu.live/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :sequoia

  app "Midulive.app"

  zap trash: [
    "~/Library/Application Support/Midulive",
    "~/Library/Caches/dev.midu.midulive",
    "~/Library/Logs/Midulive",
    "~/Library/Preferences/dev.midu.midulive.plist",
    "~/Library/WebKit/dev.midu.midulive",
  ]
end
