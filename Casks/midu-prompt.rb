cask "midu-prompt" do
  arch arm: "arm64", intel: "x86_64"

  version "0.2.2"
  sha256 arm:   "9710bfbe166e00668056db3b29cfe973958f5958f2abec213fac40300f37af12",
         intel: "bfe3c0d4251a277580346974fa7be956207fb2317078ff0ea5452c465f883688"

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
