cask "silica" do
  version "0.1.0"
  sha256 "392405a6d5c1182e18aa69e492131bf0562da50bd2e291f64507ce24623fa95a"

  url "https://github.com/vbcherepanov/silica/releases/download/v#{version}/Silica-#{version}.dmg",
      verified: "github.com/vbcherepanov/silica/"
  name "silica"
  desc "Local LLM inference server with a menu bar app"
  homepage "https://runsilica.com/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Silica.app"

  zap trash: [
    "~/Library/Application Support/silica",
    "~/Library/Preferences/dev.silica.admin.plist",
  ]
end
