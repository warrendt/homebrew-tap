cask "dashtouch" do
  version "0.1.2"
  sha256 "1b5a1d766193519d7f34b2e1d8e2090c2c1cfb595023512764acae4aff7242a2"

  url "https://github.com/warrendt/dashtouch/releases/download/v#{version}/Dashtouch-#{version}-macOS-arm64.zip"
  name "Dashtouch"
  desc "Menu bar controls for an ESP32-S3 fingerprint reader"
  homepage "https://github.com/warrendt/dashtouch"

  depends_on arch: :arm64
  depends_on macos: :sequoia

  app "Dashtouch.app"

  uninstall quit: "com.dashtouch.menubar"

  zap trash: [
    "~/Library/Caches/com.dashtouch.menubar",
    "~/Library/Preferences/com.dashtouch.menubar.plist",
  ]

  caveats <<~EOS
    Before uninstalling or upgrading, turn off the built-in helper and menu app
    login options in Dashtouch > Settings > General.
  EOS
end
