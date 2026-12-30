# typed: true
# frozen_string_literal: true

# Formula for the public tap repo rudderagents/homebrew-tap (Formula/rudder.rb); see README「发布 rudder」.
# Split of roles: the cask (rudder-cask.rb, Casks/rudder.rb) installs the Mac app; this formula is the
# command-line daemon for Linux (x64 / arm64) and for terminal-only Mac installs.
# Fill in version and both sha256 values from `rudderd/scripts/build-release.sh` for every release.
# The sha256 values below are not final: replace them with the hashes of the notarized
# release tarballs. Do not ship hashes of local unnotarized builds.
# Daemon, launcher, and protocol are open source (Apache-2.0) in the public source repo
# rudderagents/rudder. First-party release assets still attach to this tap
# (tag rudder-v<version>): users get the notarized binaries, and homebrew-core only accepts
# formulae built from source. Users install with `brew install rudderagents/tap/rudder`.
class Rudder < Formula
  desc "Computer side of Rudder for Linux and the terminal"
  homepage "https://rudderagents.com/"
  version "1.1.1"

  # Release assets must be publicly downloadable: attach them to a release on this public tap
  # (tag rudder-v<version>). Keep them here even when the source repo is also public, so
  # `brew install` does not require compiling from source.
  on_macos do
    on_arm do
      url "https://github.com/rudderagents/homebrew-tap/releases/download/rudder-v#{version}/rudder-#{version}-darwin-arm64.tar.gz"
      sha256 "c2bd4c4383ce4f8a482077a0cac7b4f840a2e297dab8b33f2aa42bae871b9cc7"
    end
    on_intel do
      url "https://github.com/rudderagents/homebrew-tap/releases/download/rudder-v#{version}/rudder-#{version}-darwin-x64.tar.gz"
      sha256 "473804cf8988e74db5d88e7cc2dc3d443a03a53ca73f3b84d896cdfb6b412832"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rudderagents/homebrew-tap/releases/download/rudder-v#{version}/rudder-#{version}-linux-arm64.tar.gz"
      sha256 "73fe133a3902ab1a36a18ad710f7825805d70318b149c3ea474d8d87ed20208a"
    end
    on_intel do
      url "https://github.com/rudderagents/homebrew-tap/releases/download/rudder-v#{version}/rudder-#{version}-linux-x64.tar.gz"
      sha256 "b470f8561b59aa76209d9b03cfb74050d85fb5bf5daf2563978cd1d66387709d"
    end
  end

  def install
    # bin/rudder is the launcher; it finds this seed runtime at ../libexec/rudder-runtime relative to its real path and
    # prefers a newer runtime that rudderd has staged under RUDDER_HOME. Keep both under the same prefix.
    bin.install "bin/rudder"
    libexec.install "libexec/rudder-runtime", "libexec/rudder-runtime.version"
    prefix.install "THIRD_PARTY_NOTICES"
  end

  def caveats
    text = <<~EOS
      Run `rudder` to start it; it shows a QR code to scan with the Rudder app.
    EOS
    if OS.mac?
      text += <<~EOS
        `rudder install` keeps it running in the background and starts it at login.
        On a Mac, the Rudder app (brew install --cask rudderagents/tap/rudder) includes this daemon and can take over this install.
      EOS
    end
    text
  end

  test do
    # Through the launcher, which hands the call to the seed runtime (or a newer one in RUDDER_HOME).
    assert_match "rudder #{version}", shell_output("#{bin}/rudder --version")
    assert_match "rudder #{version}", shell_output("#{libexec}/rudder-runtime --version")
    assert_equal version.to_s, (libexec/"rudder-runtime.version").read.strip
  end
end
