cask "midulive" do
  arch arm: "arm64", intel: "x86_64"

  version "0.7.0"
  sha256 arm:   "55c6ba8cbc354e8b4ce96d2bedcc91462821bfb1887421f21bb3e48deec4302f",
         intel: "1b6e3ee131f373f32ebb89d7082c6ec530b113e2ec0e8640545112beeed3a31c"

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
