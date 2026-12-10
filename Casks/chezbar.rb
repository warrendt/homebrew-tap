cask "chezbar" do
  version "0.2.0"
  sha256 "d5d6c63e46add73ed35466b27d5e37534bf35348a6f1468fab7a55a4f8b80834"

  url "https://github.com/warrendt/homebrew-tap/releases/download/chezbar-v#{version}/chezmoi-bar-#{version}-macos-arm64.zip"
  name "ChezBar"
  desc "Menu bar status monitor and safe actions for chezmoi dotfiles"
  homepage "https://github.com/warrendt/homebrew-tap"

  livecheck do
    url :url
    regex(/^chezbar[._-]v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  depends_on arch: :arm64
  depends_on formula: "chezmoi"
  depends_on macos: :sequoia

  app "chezmoi-bar.app"

  uninstall quit: "dev.waza.chezmoi-bar"

  zap trash: [
    "~/Library/Application Support/chezmoi-bar",
    "~/Library/Preferences/dev.waza.chezmoi-bar.plist",
  ]
end
