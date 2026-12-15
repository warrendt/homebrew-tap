cask "docvoice" do
  version "1.3.0"
  sha256 "da917a8580b03044f684dd5d508304d264d1918574d08f80cc77575f3a8af414"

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
