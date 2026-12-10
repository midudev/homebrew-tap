cask "midulive" do
  version "0.3.0"
  sha256 "e26cd5c4ce6c58b9b2f068d634b8ae42b6e414098b710e3bf56827278d7b75d5"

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
