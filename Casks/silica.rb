cask "silica" do
  version "0.2.0"
  sha256 "b1daa1a87d595e4279202b444386100b096464dd665da9464c20d8d6a79eef11"

  url "https://github.com/vbcherepanov/silica/releases/download/v#{version}/Silica-#{version}.dmg"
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
