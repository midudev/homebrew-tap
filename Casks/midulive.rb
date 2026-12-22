cask "midulive" do
  arch arm: "arm64", intel: "x86_64"

  version "0.5.0"
  sha256 arm:   "f0580f93c485455fb6682fee6c5e3e8fd065d5b844030d03853e6d776153c2fb",
         intel: "8d9f34d36a8f51e8704a736196fd6ce8624812ddec85238b830612840c675618"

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
