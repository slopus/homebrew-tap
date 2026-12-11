cask "happy" do
  arch arm: "arm64", intel: "x64"

  version "2026.12.3"
  sha256 arm:          "f489a862c6b8c9dad23772f79f177774032fc72324934308aa085db56c7d9bcc",
         intel:        "f7982f1ef4b43979fbe4c10b9534d855e2c8ef906ab932e33f128b2c91ac8e99",
         arm64_linux:  "501aae4664bcd59aa0d837c7ae78853d4b48274ce33485578965f44f05af1431",
         x86_64_linux: "c6096bf3997357a581d289b20584a431f6574863887ed70893b186e72b0a78ce"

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
