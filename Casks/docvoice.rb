# Staged cask: release tag `docvoice-v1.2.0` is not yet published on
# warrendt/homebrew-tap. SHA-256 is from the local Developer ID signed build
# (pre-notarization) and must be updated after notarization & stapling.
cask "docvoice" do
  version "1.2.0"
  sha256 "5fccf4f28afe457dda13635e300bbca4fe1e970f12ef90c3dba5f4802f439f6c"

  url "https://github.com/warrendt/homebrew-tap/releases/download/docvoice-v#{version}/DocVoice-#{version}-macos-arm64.zip"
  name "DocVoice"
  desc "Menu bar document reader with neural text-to-speech"
  homepage "https://github.com/warrendt/homebrew-tap#docvoice"

  livecheck do
    url :url
    regex(/^docvoice[._-]v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "DocVoice.app"

  uninstall quit: "com.warren.docvoice"

  zap trash: [
    "~/Library/Logs/DocVoice.log",
    "~/Library/Preferences/com.warren.docvoice.plist",
  ]
end
