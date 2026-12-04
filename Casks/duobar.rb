cask "duobar" do
  version "1.4.2"
  sha256 "97c1e565f07944ca94884ebefc30a93afaa6b6a6e1fb28d70e2d01081a7cbfef"

  url "https://github.com/Mikeli7666/DuoBar/releases/download/v#{version}/DuoBar-#{version}.dmg"
  name "DuoBar"
  desc "Menu bar indicator for battery, network, and volume"
  homepage "https://github.com/Mikeli7666/DuoBar"

  auto_updates true
  depends_on macos: :ventura

  app "DuoBar.app"

  uninstall quit: "com.mikeli.duobar"

  zap trash: [
    "~/Library/Caches/com.mikeli.duobar",
    "~/Library/HTTPStorages/com.mikeli.duobar",
    "~/Library/Preferences/com.mikeli.duobar.plist",
  ]
end
