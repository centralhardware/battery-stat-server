cask "battery-agent" do
  version "0.1.3"
  sha256 "0cb8fc556ef56c83f09c78297e790d636d6394e5237755bc287b54534b4f3652"

  url "https://github.com/centralhardware/rustBatteryStatServer/releases/download/agent-v#{version}/battery-agent-#{version}.dmg"
  name "battery-agent"
  desc "Reports battery stats to BatteryStatServer"
  homepage "https://github.com/centralhardware/rustBatteryStatServer"

  pkg "Install battery-agent.pkg"

  # Mirrors packaging/uninstall.command.
  uninstall launchctl: "me.centralhardware.battery-agent",
            pkgutil:   "me.centralhardware.battery-agent",
            delete:    "/Library/Logs/battery-agent.log"

  zap trash: "/Library/Preferences/me.centralhardware.battery-agent.plist"
end
