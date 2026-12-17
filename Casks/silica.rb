cask "silica" do
  version "0.2.1"
  sha256 "b7541864ab378ad15a78dcc5f42b9e4494ffeac91427d9ee5d2fa74be66e3374"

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

  zap trash: [
    "~/Library/Application Support/silica",
    "~/Library/Preferences/dev.silica.admin.plist",
  ]
end
