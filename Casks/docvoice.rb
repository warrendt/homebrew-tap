# Staged cask: release tag `docvoice-v1.2.0` is not yet published on
# warrendt/homebrew-tap. SHA-256 is from the notarized, stapled local release zip
# ready to upload once approved.
cask "docvoice" do
  version "1.2.0"
  sha256 "daa75d69c86f8413efe58cf6ab91a3d169f03747b664daae8531cac4c327873a"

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
