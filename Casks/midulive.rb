cask "midulive" do
  arch arm: "arm64", intel: "x86_64"

  version "0.6.0"
  sha256 arm:   "9b39e00ffe863706c8f39fb7107a76a840409d65dd6cf1e7f7f91159d7015446",
         intel: "37ed882f9357b775b0619c003cdbd17f312f45f3e2b21161e14bbc63b2a5b40d"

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
