cask "silica" do
  version "0.2.3"
  sha256 "c86ac0d478345962cb5dabb07e176ef51ca422e1319741315661aeb9b55074f4"

  url "https://github.com/vbcherepanov/silica/releases/download/v#{version}/Silica-#{version}.dmg"
  name "silica"
  desc "Local LLM inference server with a menu bar app"
  homepage "https://runsilica.com/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Silica.app"
  binary "#{appdir}/Silica.app/Contents/Resources/silica"

  zap trash: [
    "~/Library/Application Support/silica",
    "~/Library/Preferences/dev.silica.admin.plist",
  ]
end
