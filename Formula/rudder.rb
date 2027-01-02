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
  version "1.1.4"

  # Release assets must be publicly downloadable: attach them to a release on this public tap
  # (tag rudder-v<version>). Keep them here even when the source repo is also public, so
  # `brew install` does not require compiling from source.
  on_macos do
    on_arm do
      url "https://github.com/rudderagents/homebrew-tap/releases/download/rudder-v#{version}/rudder-#{version}-darwin-arm64.tar.gz"
      sha256 "95649583387f7971f80c0ca92da1d1b5ad6bf6bc8bd62e2403a9e4c3994c60e4"
    end
    on_intel do
      url "https://github.com/rudderagents/homebrew-tap/releases/download/rudder-v#{version}/rudder-#{version}-darwin-x64.tar.gz"
      sha256 "4e858352a3557da7a3669fdddb11e64d18b56cbdfa7ccee092caf00da6b690d7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rudderagents/homebrew-tap/releases/download/rudder-v#{version}/rudder-#{version}-linux-arm64.tar.gz"
      sha256 "f548be0cc246cfb872de3cbf0f8c9ee82755dd460ec0b04175e6471df619df4f"
    end
    on_intel do
      url "https://github.com/rudderagents/homebrew-tap/releases/download/rudder-v#{version}/rudder-#{version}-linux-x64.tar.gz"
      sha256 "dfd860c17574e0120378b66a4eba3a44d3cfe7738548d6a064a4a283f3c7dc63"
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
