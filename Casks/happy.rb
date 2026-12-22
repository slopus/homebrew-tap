cask "happy" do
  arch arm: "arm64", intel: "x64"

  version "2026.12.6"
  sha256 arm:          "93db31f83fab9549df69b1a0b21276460f62f9f16a146bd9c968e0b1c20844c2",
         intel:        "3cef0790d6559a6407b4a96d66fa667e1c60447cd1ec565c0c4aa21600c7f681",
         arm64_linux:  "8b5413583d58c6cf707f532e60e5e261e169aacef02746b2f825f65e3664af01",
         x86_64_linux: "b70f3844a17a39a02049ac26e30c02f953be130b1f5dd1522afd6a4cbd5f6bb2"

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
