<p align="center"><img src="docs/images/icon.png" width="128" alt="PlayIsPlay icon"></p>

# PlayIsPlay

Press the play key on your Mac with nothing playing, and macOS opens Apple Music.
PlayIsPlay is a small, free menu-bar app that stops that and opens **your** player instead.

**Website:** <https://gui-uxdoccom.github.io/PlayIsPlay/>

- **Spotify** opens in the background and starts playing.
- **Other apps** (Amazon Music, Deezer, TIDAL, Plexamp, Qobuz, YouTube Music desktop) open, but you press play yourself. They are labelled "opens only" in the menu.
- **Websites** (YouTube Music, Amazon Music, or any address you enter) open in your default browser.
- **Open Apple Music** in the menu still lets you use Music when you want it.

PlayIsPlay never asks for Accessibility access. The only permission it needs is
"control Spotify", which macOS asks for the first time it starts playback.

Requires macOS 13 (Ventura) or later.

<p align="center">
  <img src="docs/images/menu.png" width="300" alt="PlayIsPlay menu with Automatic selected, listing Spotify, the YouTube Music and Amazon Music websites, and a custom website option">
  
</p>

## Install

### Homebrew (recommended)

Homebrew builds the app on your Mac, so there is no security warning.

```bash
brew tap gui-uxdoccom/playisplay https://github.com/gui-uxdoccom/PlayIsPlay
brew trust gui-uxdoccom/playisplay
brew install playisplay
brew services start playisplay
```

`brew trust` tells Homebrew you accept formulae from this repository; recent Homebrew versions refuse to install from third-party taps without it.
The last command starts PlayIsPlay now and at every login.
To update: `brew upgrade playisplay`. macOS asks for the Spotify permission again after each update.

### Download

1. Download `PlayIsPlay-<version>.zip` from the [releases page](https://github.com/gui-uxdoccom/PlayIsPlay/releases) and move `PlayIsPlay.app` to Applications.
2. Open it. macOS blocks it, because the app is not signed with a paid Apple developer certificate.
3. Go to **System Settings → Privacy & Security**, scroll down and choose **Open Anyway**.
4. Turn on **Launch at login** from the menu-bar icon if you want it to start automatically.

## Use

Click the play/pause icon in the menu bar.

| Menu item | What it does |
|---|---|
| Automatic (last used app) | Picks a running player, otherwise the one you used last. Never picks a website. |
| A player or website | Always sends the play key there. |
| Custom website… | Opens any web address you enter. |
| Last: … | What happened the last time PlayIsPlay stepped in. |
| Pause routing | Turns PlayIsPlay off until you turn it back on. |
| Open Apple Music | Opens Music and leaves it alone until you quit it. |
| Play key did nothing? | Explains why, and names the browsers that may be holding the play key. |
| Quit PlayIsPlay | Quits. A Homebrew install first shows the command that starts it again. |

<p align="center"><img src="docs/images/custom-website.png" width="380" alt="Dialog titled Website to open on play, with a field for a web address and Cancel and Save buttons"></p>

## Good to know

- PlayIsPlay reacts to **any** launch of Apple Music, not only the play key. Connecting Bluetooth headphones or double-clicking a music file can trigger it too. Use **Open Apple Music** or **Pause routing** when you want Music.
- If the play key already controls a player that is open, macOS never launches Music and PlayIsPlay does nothing. A browser tab with a video or music in it counts, even when paused. Choose **Play key did nothing?** in the menu to see which browsers are open. macOS does not tell other apps exactly who holds the key, so PlayIsPlay can only point at likely candidates.
- A Homebrew install is not in the Applications folder, so it cannot be reopened from Finder or Spotlight after you quit it. It starts again at the next login, or straight away with `brew services restart playisplay`.
- A website opens in a new tab each time; PlayIsPlay cannot tell whether it is already open.
- Only Spotify can be started automatically. The other players offer no way to do it without Accessibility access, which this app will not ask for.
- If you declined the Spotify permission, turn it on under **System Settings → Privacy & Security → Automation**.

## Develop

No third-party dependencies and no Docker: this is a native macOS app, so it builds with Apple's own tools.

```bash
swift build                 # compile (Command Line Tools are enough)
swift test                  # unit tests (needs full Xcode selected, see below)
./scripts/release.sh        # build dist/PlayIsPlay.app and the release zip
open dist/PlayIsPlay.app    # run it
```

`swift test` needs the test framework that ships with Xcode. If only the Command Line Tools are selected, run:

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test
```

Layout:

- `Sources/PlayIsPlayCore` – the decisions (which player to pick, website validation). Fully unit-tested.
- `Sources/PlayIsPlay` – the menu-bar app.
- `scripts/` – packaging. `Formula/` – the Homebrew formula.

### Releasing

1. Update `VERSION` and `CHANGELOG.md`, merge to `main`, and tag `v<version>`.
2. Run `./scripts/release.sh` and attach the zip to the GitHub release.
3. Update `url` and `sha256` in `Formula/playisplay.rb` to the new tag's source archive.

Signing and notarising are optional and need a paid Apple Developer account.
Copy `.env.example` to `.env` and fill in `SIGN_IDENTITY` and `NOTARY_PROFILE`; the release script picks them up.

To roll back a bad release, point the formula back at the previous tag and delete the GitHub release.

## Licence

MIT. See [LICENSE](LICENSE).
