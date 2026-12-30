cask "happy" do
  arch arm: "arm64", intel: "x64"

  version "2026.12.7"
  sha256 arm:          "bd3e06e2bac68c6f294c42be75ced4e2755441942096e52e1c71da5418e00aa9",
         intel:        "e5dfd5e272319b7eb425ce1c5dda2205527b5a525714391fe7c701cdfdf69734",
         arm64_linux:  "309af4572f839d8f57dbcbfc806c1969b4ec48bdff0fd2357fc21d90250393f4",
         x86_64_linux: "22d08f756a6d41881b8a9a4389d80ee136fcf067bc3e75737b412ebcccd60d79"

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

    auto_updates true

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
