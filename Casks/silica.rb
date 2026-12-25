cask "silica" do
  version "0.2.2"
  sha256 "661a6fec016f6af1ce1d2cf1830ee2f130d2f7ec72afb421735b03ae3e808339"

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
