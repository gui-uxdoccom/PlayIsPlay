# PlayIsPlay v0.1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn the PlayRouter spike into a tested, installable macOS menu-bar app named PlayIsPlay.

**Architecture:** A Swift package with a pure-logic library (`PlayIsPlayCore`) that decides where the play key goes and validates input, and a thin AppKit executable (`PlayIsPlay`) that observes app launches, shows the menu and talks to the system. Shell scripts assemble the `.app`; a Homebrew formula builds it from source.

**Tech Stack:** Swift 5 language mode, AppKit, ServiceManagement, Swift Testing, bash, Homebrew.

**Spec:** `docs/superpowers/specs/2026-11-30-playisplay-v0.1-design.md`

## Global Constraints
- macOS 13+; no third-party dependencies; builds with Command Line Tools only.
- Name `PlayIsPlay`, bundle ID `com.gui-ux.playisplay`, version from the `VERSION` file (`0.1.0`).
- No Accessibility API, no event posting.
- Conventional Commits on branch `feat/v0.1-release-ready`.

## Review Focus
1. Saved choice points at a player that was uninstalled → falls back to Automatic, never crashes or does nothing silently.
2. Custom website input that is not a web address (`javascript:alert(1)`, `file:///etc/hosts`, `ftp://x.com`, empty, spaces) → rejected.
3. Automatic with no player installed → returns nothing, so Apple Music is left alone.
4. Last-used player is installed but not running while another is running → the running one wins.
5. App launched from a Homebrew path → login toggle hidden (`/opt/homebrew/opt/…`, `/usr/local/Cellar/…`).

---

### Task 1: Core logic (`PlayIsPlayCore`)
**Files:** Create `Package.swift`, `VERSION`, `Sources/PlayIsPlayCore/{Player,Catalogue,TargetChooser,SiteURL,InstallSource}.swift`, `Tests/PlayIsPlayCoreTests/{TargetChooserTests,SiteURLTests,InstallSourceTests}.swift`.

**Interfaces — Produces:**
- `struct Player { name; bundleID: String?; webURL: URL?; playScript: String?; var id: String; static func app(_:_:playScript:); static func web(_:_:) }`
- `enum Catalogue { static let apps: [Player]; static let sites: [Player]; static let appleMusicIDs: Set<String> }`
- `func chooseTarget(preferredID: String?, lastUsedID: String?, installedApps: [Player], runningIDs: Set<String>, sites: [Player]) -> Player?`
- `enum SiteURL { static func normalise(_ text: String) -> URL?; static func customSite(from stored: String?) -> Player? }`
- `enum InstallSource { static func isHomebrew(bundlePath: String) -> Bool }`

- [ ] Write the tests (Review Focus 1–5 plus the happy paths), run `swift test`, see them fail.
- [ ] Implement, run `swift test`, all pass.
- [ ] Commit `feat: add core routing logic with tests`.

### Task 2: Menu-bar app (`PlayIsPlay`)
**Files:** Create `Sources/PlayIsPlay/{main,AppDelegate}.swift`; delete `PlayRouter/`.
**Consumes:** everything from Task 1.
- [ ] Port the spike's behaviour onto the core API; add the first-run note (`didShowWelcome` default) and hide the login toggle when `InstallSource.isHomebrew`.
- [ ] `swift build` succeeds. Commit `feat: add menu-bar app`.

### Task 3: App bundle and release tooling
**Files:** Create `Resources/Info.plist` (with `__VERSION__`), `scripts/make-icon.swift`, `Resources/AppIcon.icns`, `scripts/bundle.sh <binary> <output-dir>`, `scripts/release.sh`, `.env.example`.
- [ ] `scripts/bundle.sh` assembles and signs `PlayIsPlay.app` (ad hoc unless `SIGN_IDENTITY` is set).
- [ ] `scripts/release.sh` builds arm64 + x86_64, merges with `lipo`, bundles into `dist/`, zips, prints the SHA-256; notarises only when `NOTARY_PROFILE` is set.
- [ ] Verify: `lipo -archs` shows both, `codesign --verify` passes, app launches. Commit `build: add app bundle and release scripts`.

### Task 4: Homebrew formula
**Files:** Create `Formula/playisplay.rb`.
- [ ] Formula: `swift build --disable-sandbox -c release`, then `scripts/bundle.sh` into `prefix`; `service` block; caveats.
- [ ] Verify with a throwaway local tap pointing at a local tarball: install, launch, uninstall, untap. Commit `build: add Homebrew formula`.

### Task 5: Docs and CI
**Files:** Create `README.md`, `CHANGELOG.md`, `LICENSE`, `.github/workflows/ci.yml` (build + unit tests on PRs to `main` only).
- [ ] Commit `docs: add README, changelog, licence and CI`.
