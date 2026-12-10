cask "midulive" do
  version "0.4.0"
  sha256 "b2ac8c368d4353e7614baab9bb2a60e4267e98ebb5fe8963d3072bb64e98b528"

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
