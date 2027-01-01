cask "midu-prompt" do
  arch arm: "arm64", intel: "x86_64"

  version "0.1.0"
  sha256 arm:   "446783d80443cb826480d53d288a30a6d27f4eb38c281d9ab161e6302addbe47",
         intel: "1293238b02469be81781581bfcd2051fd94eae5dd7cbe65706f3d105978851c1"

  url "https://github.com/midudev/midu-prompt/releases/download/v#{version}/MiduPrompt-#{version}-macos-#{arch}.zip"
  name "MiduPrompt"
  desc "Teleprompter that follows your voice"
  homepage "https://github.com/midudev/midu-prompt"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :sonoma

  app "MiduPrompt.app"

  zap trash: [
    "~/Library/Application Support/midu-prompt",
    "~/Library/Caches/dev.midu.prompt",
    "~/Library/Preferences/dev.midu.prompt.plist",
  ]
end
