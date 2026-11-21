# typed: true
# frozen_string_literal: true

class Rudder < Formula
  desc "Pair your iPhone with the coding agents on this Mac"
  homepage "https://github.com/rudderagents/homebrew-tap"
  version "1.0.0"

  depends_on :macos

  # Release assets must be publicly downloadable: attach them to a release on this public tap
  # (tag rudder-v<version>). Keep them here even when the source repo is also public, so
  # `brew install` does not require compiling from source.
  if Hardware::CPU.arm?
    url "https://github.com/rudderagents/homebrew-tap/releases/download/rudder-v#{version}/rudder-#{version}-darwin-arm64.tar.gz"
    sha256 "165338e5537ed3a80d44a22fca600a70b7720377300c0ef112831414a770f6a8"
  else
    url "https://github.com/rudderagents/homebrew-tap/releases/download/rudder-v#{version}/rudder-#{version}-darwin-x64.tar.gz"
    sha256 "cfeab0592a6154663846ab6eadeba514253e20fd772e6ad9e09fb642b481eb68"
  end

  def install
    bin.install "rudder"
    prefix.install "THIRD_PARTY_NOTICES"
  end

  def caveats
    <<~EOS
      Run `rudder` to start it; it shows a QR code to scan with the Rudder app.
      `rudder install` keeps it running in the background and starts it at login.
    EOS
  end

  test do
    assert_match "rudder #{version}", shell_output("#{bin}/rudder --version")
  end
end
