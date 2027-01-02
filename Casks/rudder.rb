# typed: true
# frozen_string_literal: true

# Cask for the public tap repo rudderagents/homebrew-tap (Casks/rudder.rb).
# The Mac app bundles the daemon and installs the `rudder` command itself, so this cask declares no
# `binary` stanza (it would clash with the formula's bin/rudder). The formula in rudder.rb is for
# Linux and for terminal-only installs. Users install with `brew install --cask rudderagents/tap/rudder`.
cask "rudder" do
  version "1.0.6,36"
  sha256 "3e03d64422af2c137430ad21796f2e2ff9615491e1bb629884a35dd0067c00c7"

  url "https://rudderagents.com/mac/Rudder-#{version}-35-mac.dmg"
  name "Rudder"
  desc "Drive the coding agents on this Mac from your iPhone"
  homepage "https://rudderagents.com/"

  livecheck do
    url "https://rudderagents.com/mac/appcast.xml"
    strategy :sparkle
  end

  auto_updates true
  depends_on macos: ">= :sonoma"

  app "Rudder.app"

  # The daemon data directory under Application Support (pairings) is shared with the
  # formula install, so zap leaves it alone.
  zap trash: [
    "~/Library/Caches/com.zysuccess.rudder.mac",
    "~/Library/Preferences/com.zysuccess.rudder.mac.plist",
  ]
end
