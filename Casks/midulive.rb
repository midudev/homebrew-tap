cask "midulive" do
  arch arm: "arm64", intel: "x86_64"

  version "0.7.2"
  sha256 arm:   "c2ab546a3260dfdd672f45bd3fa1eda89095a6fae23966099238e35863ef8928",
         intel: "3c83867f50bd844fea4745e9205648ff0fc358713d7f1d682dcb4f6183802151"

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
