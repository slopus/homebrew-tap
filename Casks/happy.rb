cask "happy" do
  arch arm: "arm64", intel: "x64"

  version "2026.12.4"
  sha256 arm:          "55f937cda1038547713fa24b73364d16ca93e30000d0d01858e15bb6c27f7b8a",
         intel:        "bd9ad17c8d3e6a738917dc03ad9bb9ce6ca082ff46f40d59ad63c2612641afb7",
         arm64_linux:  "00f1026b9833bf78c12513103ce5dbe5c8ba865885fce613c12fe53003200d98",
         x86_64_linux: "13067ac296393a2c3d4fd20060339e2ccfd5bd94fb928ea2d9594a8b33da8b2f"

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
