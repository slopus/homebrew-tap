cask "happy" do
  arch arm: "arm64", intel: "x64"

  version "2026.12.5"
  sha256 arm:          "2e54676ff0fa248c3ddace2bbc985db1bd428230bd55c7e6f7c16775a06696e9",
         intel:        "6ae291182dd6299df0318a2fd7dc6f866d68a703b943651de10d97d118fe9841",
         arm64_linux:  "5412b19f5be597d0a1d6f9c7556efa3afd8ef5d8595ef24c5a8a4e0c26eee0b1",
         x86_64_linux: "d63968bcc74b88519ea4278f0365142ec5d474d022b3caa48053324a43c87b51"

  on_macos do
    url "https://github.com/slopus/happy-desktop/releases/download/v#{version}/Happy-#{version}-#{arch}.dmg"

    auto_updates true

    app "Happy.app"

    caveats <<~EOS
      Happy is a desktop app, not a terminal command. To open it:
        1. Press Cmd+Space to open Spotlight.
        2. Type "Happy" and press Return.
      Happy is installed at #{appdir}/Happy.app; `open -a Happy` also works.

      A `happy` command in your terminal is the older Happy CLI, not this app.
    EOS
  end
  on_linux do
    url "https://github.com/slopus/happy-desktop/releases/download/v#{version}/Happy-#{version}-#{arch}.AppImage"

    app_image "Happy-#{version}-#{arch}.AppImage", target: "Happy.AppImage"
    binary "Happy-#{version}-#{arch}.AppImage", target: "happy-desktop"

    caveats <<~EOS
      Launch Happy with `happy-desktop`, or open ~/Applications/Happy.AppImage.

      A `happy` command in your terminal is the older Happy CLI, not this app.
    EOS
  end

  name "Happy"
  desc "Agent-first desktop workspace"
  homepage "https://happy.engineering/desktop/"

  livecheck do
    url "https://github.com/slopus/happy-desktop/releases/latest"
    strategy :github_latest
  end
end
