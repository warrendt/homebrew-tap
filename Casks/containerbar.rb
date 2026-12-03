cask "containerbar" do
  version "0.1.0"
  sha256 "bbbda6ba6113b304bc9f50306b195ecbc3d67c32064de4b831662794512e0898"

  url "https://github.com/warrendt/containerbar/releases/download/v#{version}/ContainerBar-#{version}-macos-arm64.zip"
  name "ContainerBar"
  desc "Menu bar app for Apple container"
  homepage "https://github.com/warrendt/containerbar"

  depends_on arch: :arm64
  depends_on macos: :sequoia

  app "ContainerBar.app"

  caveats <<~EOS
    #{token} is ad-hoc signed and not notarized by Apple.
    If macOS blocks the app on first launch, install with `--no-quarantine` or run:
      xattr -cr /Applications/ContainerBar.app
  EOS
end
