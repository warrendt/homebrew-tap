cask "dashtouch" do
  version "0.1.1"
  sha256 "72b698e066ced565cea9a1bd6aa568e0d893b8d44e4060559793cec3455346fc"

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
