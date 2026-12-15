# Staged cask: release tag `stressbar-v0.1.0` is not yet published on
# warrendt/homebrew-tap. SHA-256 is from the notarized, stapled local release zip
# ready to upload once approved.
cask "stressbar" do
  version "0.1.0"
  sha256 "0c59f6f0f45896c03efc786026ebb02e4dc672e76217edf4163b5a04e6513323"

  url "https://github.com/warrendt/homebrew-tap/releases/download/stressbar-v#{version}/StressBar-#{version}-macos-arm64.zip"
  name "StressBar"
  desc "Menu bar heart-rate stress monitor and meeting-correlation tracker"
  homepage "https://github.com/warrendt/homebrew-tap#stressbar"

  livecheck do
    url :url
    regex(/^stressbar[._-]v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  depends_on arch: :arm64
  depends_on macos: :golden_gate

  app "StressBar.app"

  uninstall quit: "dev.wdt.stressbar"

  zap trash: [
    "~/.stressbar",
    "~/Library/Preferences/dev.wdt.stressbar.plist",
  ]
end
