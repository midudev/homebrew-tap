cask "midu-prompt" do
  arch arm: "arm64", intel: "x86_64"

  version "0.2.1"
  sha256 arm:   "d8fc712e7ae82f764d28db5665e40f9193d4131b41be25a8e938d972f9902d99",
         intel: "affdfacabff6e8274f88ee03ff3ea3b71c69599568e12ffe89d9585a08a63d4f"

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
