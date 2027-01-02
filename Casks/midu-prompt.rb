cask "midu-prompt" do
  arch arm: "arm64", intel: "x86_64"

  version "0.2.0"
  sha256 arm:   "d94e2af1815de130ca73e44a23ed09224449f84063f43ae5534e195c65257067",
         intel: "322260c47019e75eadbff8f43848a0804d419a3b800c89bc283ec94a65b1f00c"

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
