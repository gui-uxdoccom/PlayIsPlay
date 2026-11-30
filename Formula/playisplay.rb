class Playisplay < Formula
  desc "Send the Mac play key to Spotify or your own player instead of Apple Music"
  homepage "https://github.com/gui-uxdoccom/PlayIsPlay"
  url "https://github.com/gui-uxdoccom/PlayIsPlay/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"
  license "MIT"
  head "https://github.com/gui-uxdoccom/PlayIsPlay.git", branch: "main"

  depends_on macos: :ventura

  uses_from_macos "swift" => :build

  def install
    system "swift", "build", "--disable-sandbox", "-c", "release"
    system "scripts/bundle.sh", ".build/release/PlayIsPlay", prefix
  end

  service do
    run opt_prefix/"PlayIsPlay.app/Contents/MacOS/PlayIsPlay"
    process_type :interactive
  end

  def caveats
    <<~EOS
      PlayIsPlay is a menu-bar app. Start it now and at every login with:
        brew services start playisplay

      Or run it once with:
        open #{opt_prefix}/PlayIsPlay.app

      macOS asks to let PlayIsPlay control Spotify the first time it starts
      playback, and again after each upgrade.
    EOS
  end

  test do
    assert_predicate prefix/"PlayIsPlay.app/Contents/MacOS/PlayIsPlay", :executable?
    assert_match version.to_s, (prefix/"PlayIsPlay.app/Contents/Info.plist").read
  end
end
