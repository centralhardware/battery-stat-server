cask "battery-agent" do
  version "0.1.2"
  sha256 "c3fa917721033d1be7dab39584d095a01d4ca1103557ff51eb722a1be9639dbd"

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
