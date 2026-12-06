class Playisplay < Formula
  desc "Send the Mac play key to Spotify or your own player instead of Apple Music"
  homepage "https://github.com/gui-uxdoccom/PlayIsPlay"
  url "https://github.com/gui-uxdoccom/PlayIsPlay/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "37e8e981bf5a8c9995fb069e4a60ee99e9af94ecc1525bbf4da4affbb87a67a5"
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

      It is not in your Applications folder. If you quit it from its menu,
      start it again with:
        brew services restart playisplay

      macOS asks to let PlayIsPlay control Spotify the first time it starts
      playback, and again after each upgrade.
    EOS
  end

  test do
    assert_predicate prefix/"PlayIsPlay.app/Contents/MacOS/PlayIsPlay", :executable?
    assert_match version.to_s, (prefix/"PlayIsPlay.app/Contents/Info.plist").read
  end
end
