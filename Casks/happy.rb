cask "happy" do
  arch arm: "arm64", intel: "x64"

  version "2026.12.2"
  sha256 arm:          "87c4c49946add2250e532f00287fd6f0b662f1d92e58a0302d3d16a4aed1676d",
         intel:        "f9fd3362d2db09aee960ec2e029529d7fb17737aefbec029f597d4782808c6ad",
         arm64_linux:  "14f6dae3a7b4be1c5c3159c23102f92de9ab2bde61f02838970fadc6162f75eb",
         x86_64_linux: "3414bdae9d7ff1c3dc0bb447b4562fd09b11245fccf2529d33128974e1fe6e5f"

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
