cask "midulive" do
  version "0.2.0"
  sha256 "72cb5a1b57b5b0ca184cd8a25071429d4db905f8b23b2dee99f967587fda9e1c"

  url "https://github.com/midudev/midulive/releases/download/v#{version}/Midulive-#{version}-macos-arm64.zip"
  name "Midulive"
  desc "Live streaming and recording studio"
  homepage "https://midu.live/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Midulive.app"

  zap trash: [
    "~/Library/Application Support/Midulive",
    "~/Library/Caches/dev.midu.midulive",
    "~/Library/Logs/Midulive",
    "~/Library/Preferences/dev.midu.midulive.plist",
    "~/Library/WebKit/dev.midu.midulive",
  ]
end
