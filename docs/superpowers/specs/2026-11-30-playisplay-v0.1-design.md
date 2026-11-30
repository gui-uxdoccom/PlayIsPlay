# PlayIsPlay v0.1 — design

## Intent
Pressing the Mac play key with nothing playing opens Apple Music. People who use
Spotify (or another player) want their player instead. PlayIsPlay is a free
menu-bar app that blocks that Apple Music launch and sends the user to the
player they chose, starting playback where it can.

## Goals
- Picker in the menu bar: installed player apps, websites (YouTube Music, Amazon Music, one custom address), and "Automatic".
- Spotify opens in the background and starts playing.
- Every other target opens only, and is labelled that way.
- "Open Apple Music" lets Music through on purpose; "Pause routing" turns everything off.
- Installable for free, with no Gatekeeper warning, without a paid Apple Developer account.

## Non-goals (v0.1)
- Starting playback in players other than Spotify.
- Mac App Store distribution, auto-update.

## Anti-goals
- Asking for Accessibility access. The only permission is "control Spotify".
- Killing an Apple Music that the user opened deliberately through the menu.

## Constraints
- macOS 13 or later. Swift, AppKit, no third-party dependencies.
- App name `PlayIsPlay`, bundle identifier `com.gui-ux.playisplay`, version `0.1.0`.
- Must build with the Xcode Command Line Tools alone (no full Xcode).
- No signing certificate is available today; signing and notarising must be switchable on later without restructuring.

## Approaches to distribution
| | Cost | User experience |
|---|---|---|
| A. Homebrew formula in our own tap, built from source on the user's Mac | free | two `brew` commands, no warning; Spotify permission is asked again after each update |
| B. Unsigned zip download | free | must approve under Privacy & Security → Open Anyway |
| C. Developer ID + notarisation | $99/year | download and open |

Chosen: **A**, with B as a plain download, and C scripted but switched off (the
owner has no developer account yet).

## Decided
- Explicit picker choice always wins. "Automatic" picks a running app (last used first), then the last used app, then the first installed one; it never picks a website, and with no player installed it leaves Apple Music alone.
- Custom website: `http`/`https` only, host must contain a dot; a bare host gets `https://` added.
- Homebrew installs start at login through `brew services`; the in-app "Launch at login" toggle is hidden for them because the app's path changes on every upgrade.
- First launch shows one note explaining the menu-bar icon and the upcoming Spotify permission prompt.
- The formula lives in this repository (`Formula/playisplay.rb`), so one repo serves as source and tap.

## Left to the builder
- Icon artwork (a simple generated placeholder is acceptable).
- Internal file layout within the two targets.
