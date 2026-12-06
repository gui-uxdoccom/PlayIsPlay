# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Changed
- Website mentions version 0.2.0 and answers two new questions: why the play key can do nothing, and how to update or restart the app.

## [0.2.0] - 2026-12-06

### Added
- Promo website at https://gui-uxdoccom.github.io/PlayIsPlay/ (served from `docs/`).
- Website discoverability: FAQ section, search and share metadata, share image, `sitemap.xml`, `robots.txt` and `llms.txt`.
- "Play key did nothing?" menu item that explains when another app holds the play key and names the browsers that are open.
- Homebrew installs confirm before quitting and offer to copy the command that starts the app again.
- Website: anonymous, cookie-free visit counting with Umami, with a note in the footer.
- A security policy (`SECURITY.md`) explaining how to report a security problem privately through GitHub.

### Security
- The test workflow now runs with read-only access to the repository.

## [0.1.0] - 2026-11-30

### Added
- Menu-bar app that blocks Apple Music launches and opens the chosen player instead.
- Spotify starts playing automatically; other apps and websites open only.
- Picker with Automatic, installed players, YouTube Music and Amazon Music websites, and a custom website.
- "Open Apple Music", "Pause routing" and "Launch at login".
- First-launch note explaining the menu-bar icon and the Spotify permission.
- Homebrew formula that builds from source, and a release script for a universal download.
