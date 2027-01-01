cask "midulive" do
  arch arm: "arm64", intel: "x86_64"

  version "0.7.1"
  sha256 arm:   "0b7180838c54617c2df08c0073902c83241889af6a063c9bf3199a25184b916c",
         intel: "72fb88bdba3c651cfcc2350aefd5434d86ef9a571a71d13107c369c0578329ac"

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
