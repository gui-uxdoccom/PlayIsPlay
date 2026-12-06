// PlayIsPlay — when macOS tries to launch Apple Music (for example the play key with
// nothing playing), stop it and send the user to the player they chose instead.

import Cocoa
import PlayIsPlayCore
import ServiceManagement

private let appName = "PlayIsPlay"

private func after(_ seconds: Double, _ work: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: work)
}

private extension Player {
    var appURL: URL? { bundleID.flatMap { NSWorkspace.shared.urlForApplication(withBundleIdentifier: $0) } }
    var isRunning: Bool {
        guard let bundleID else { return false }   // no way to tell whether a site is open in a browser
        return !NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).isEmpty
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let defaults = UserDefaults.standard
    let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    let menu = NSMenu()

    var allowMusic = false          // set by "Open Apple Music", cleared when Music quits
    var lastRoute = Date.distantPast
    var playbackAttempt = 0         // invalidates stale retry chains

    var lastOutcome: String? {
        get { defaults.string(forKey: "lastOutcome") }
        set { defaults.set(newValue, forKey: "lastOutcome"); NSLog("\(appName): \(newValue ?? "")") }
    }
    var paused: Bool {
        get { defaults.bool(forKey: "paused") }
        set { defaults.set(newValue, forKey: "paused"); updateIcon() }
    }
    var preferredID: String? {
        get { defaults.string(forKey: "preferred") }
        set { defaults.set(newValue, forKey: "preferred") }
    }
    var lastUsedID: String? {
        get { defaults.string(forKey: "lastUsed") }
        set { defaults.set(newValue, forKey: "lastUsed") }
    }
    var customSite: Player? { SiteURL.customSite(from: defaults.string(forKey: "customURL")) }
    var installedApps: [Player] { Catalogue.apps.filter { $0.appURL != nil } }
    var sites: [Player] { Catalogue.sites + (customSite.map { [$0] } ?? []) }

    // MARK: Lifecycle

    func applicationDidFinishLaunching(_ note: Notification) {
        menu.delegate = self
        statusItem.menu = menu
        updateIcon()

        let nc = NSWorkspace.shared.notificationCenter
        nc.addObserver(self, selector: #selector(appWillLaunch(_:)),
                       name: NSWorkspace.willLaunchApplicationNotification, object: nil)
        nc.addObserver(self, selector: #selector(appDidActivate(_:)),
                       name: NSWorkspace.didActivateApplicationNotification, object: nil)
        nc.addObserver(self, selector: #selector(appDidTerminate(_:)),
                       name: NSWorkspace.didTerminateApplicationNotification, object: nil)

        if !defaults.bool(forKey: "didShowWelcome") {
            defaults.set(true, forKey: "didShowWelcome")
            after(0.5) { [weak self] in self?.showWelcome() }
        }
    }

    func updateIcon() {
        let symbol = paused ? "playpause" : "playpause.fill"
        let label = paused ? "\(appName), routing paused" : appName
        statusItem.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: label)
        statusItem.button?.toolTip = label
    }

    func showWelcome() {
        let alert = NSAlert()
        alert.messageText = "\(appName) is running in your menu bar"
        alert.informativeText = """
            Look for the play/pause icon at the top of your screen. Click it to choose which player \
            the play key should open instead of Apple Music.

            The first time it starts Spotify, macOS asks whether \(appName) may control Spotify. \
            Choose Allow, otherwise Spotify opens but does not start playing.
            """
        alert.addButton(withTitle: "Got it")
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }

    // MARK: Workspace events

    @objc func appWillLaunch(_ note: Notification) {
        guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
              let id = app.bundleIdentifier, Catalogue.appleMusicIDs.contains(id) else { return }
        if paused || allowMusic { return }
        guard let target = currentTarget() else { return }   // no other player: leave Music alone
        app.forceTerminate()
        route(to: target)
    }

    @objc func appDidActivate(_ note: Notification) {
        guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
              let id = app.bundleIdentifier, Catalogue.apps.contains(where: { $0.bundleID == id }) else { return }
        lastUsedID = id
    }

    @objc func appDidTerminate(_ note: Notification) {
        guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
              let id = app.bundleIdentifier, Catalogue.appleMusicIDs.contains(id) else { return }
        allowMusic = false
    }

    // MARK: Routing

    func currentTarget() -> Player? {
        let apps = installedApps
        return chooseTarget(preferredID: preferredID, lastUsedID: lastUsedID, installedApps: apps,
                            runningIDs: Set(apps.filter(\.isRunning).map(\.id)), sites: sites)
    }

    func route(to player: Player) {
        guard Date().timeIntervalSince(lastRoute) > 2 else { return }   // debounce repeated launches
        lastRoute = Date()

        if let site = player.webURL {
            let opened = NSWorkspace.shared.open(site)
            lastOutcome = opened ? "\(player.name): opened in browser" : "\(player.name): could not open website"
            return
        }
        guard let url = player.appURL else { return }

        let config = NSWorkspace.OpenConfiguration()
        config.activates = player.playScript == nil   // can't start it for them, so bring it forward
        NSWorkspace.shared.openApplication(at: url, configuration: config) { [weak self] _, error in
            DispatchQueue.main.async {
                guard let self else { return }
                if let error {
                    self.lastOutcome = "\(player.name): could not open (\(error.localizedDescription))"
                    return
                }
                self.playbackAttempt += 1
                if let script = player.playScript {
                    self.startPlayback(script: script, name: player.name, attempt: self.playbackAttempt, triesLeft: 8)
                } else {
                    self.lastOutcome = "\(player.name): opened (cannot start playback)"
                }
            }
        }
    }

    /// Runs the play script until the player reports it is playing (cold starts need a few tries).
    func startPlayback(script: String, name: String, attempt: Int, triesLeft: Int) {
        guard attempt == playbackAttempt else { return }
        var error: NSDictionary?
        let result = NSAppleScript(source: script)?.executeAndReturnError(&error)
        if error == nil, result?.booleanValue == true { lastOutcome = "\(name): playing"; return }
        if let code = error?[NSAppleScript.errorNumber] as? Int, code == -1743 {   // user declined the permission
            lastOutcome = "\(name): opened. Allow \(appName) under Privacy & Security → Automation to start playback"
            return
        }
        guard triesLeft > 0 else { lastOutcome = "\(name): opened, but playback did not start"; return }
        after(1.5) { [weak self] in
            self?.startPlayback(script: script, name: name, attempt: attempt, triesLeft: triesLeft - 1)
        }
    }

    // MARK: Menu

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()

        addHeader("Play key opens")
        let auto = NSMenuItem(title: "Automatic (last used app)", action: #selector(pickPlayer(_:)), keyEquivalent: "")
        auto.target = self
        auto.state = preferredID == nil ? .on : .off
        menu.addItem(auto)

        for player in installedApps {
            let title = player.playScript == nil ? "\(player.name) (opens only)" : player.name
            let item = playerItem(player, title: title)
            if let url = player.appURL {
                let icon = NSWorkspace.shared.icon(forFile: url.path)
                icon.size = NSSize(width: 16, height: 16)
                item.image = icon
            }
            menu.addItem(item)
        }

        menu.addItem(.separator())
        addHeader("Websites (open in browser)")
        for site in sites {
            let item = playerItem(site, title: site.name)
            item.image = NSImage(systemSymbolName: "globe", accessibilityDescription: nil)
            menu.addItem(item)
        }
        addItem(customSite == nil ? "Custom website…" : "Change custom website…", #selector(askForCustomSite))

        menu.addItem(.separator())
        if let lastOutcome {
            addHeader("Last: \(lastOutcome)")
            menu.addItem(.separator())
        }
        addItem("Pause routing", #selector(togglePaused), checked: paused)
        addItem("Open Apple Music", #selector(openAppleMusic))
        addItem("Play key did nothing?", #selector(showPlayKeyHelp))
        if InstallSource.isHomebrew(bundlePath: Bundle.main.bundlePath) {
            addHeader("Start at login: brew services start playisplay")
        } else {
            addItem("Launch at login", #selector(toggleLoginItem), checked: SMAppService.mainApp.status == .enabled)
        }
        menu.addItem(.separator())
        addItem("Quit \(appName)", #selector(quit))
    }

    func addHeader(_ title: String) {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        item.isEnabled = false
        menu.addItem(item)
    }

    func addItem(_ title: String, _ action: Selector, checked: Bool = false) {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = self
        item.state = checked ? .on : .off
        menu.addItem(item)
    }

    func playerItem(_ player: Player, title: String) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: #selector(pickPlayer(_:)), keyEquivalent: "")
        item.target = self
        item.representedObject = player.id
        item.state = preferredID == player.id ? .on : .off
        return item
    }

    // MARK: Actions

    @objc func pickPlayer(_ sender: NSMenuItem) { preferredID = sender.representedObject as? String }
    @objc func togglePaused() { paused.toggle() }

    /// A Homebrew install lives outside Applications, so once quit there is no icon to reopen it.
    /// Say so before quitting, and hand over the command that brings it back.
    @objc func quit() {
        guard InstallSource.isHomebrew(bundlePath: Bundle.main.bundlePath) else { return NSApp.terminate(nil) }
        let alert = NSAlert()
        alert.messageText = "Quit \(appName)?"
        alert.informativeText = """
            \(appName) was installed with Homebrew, so it is not in your Applications folder and \
            cannot be reopened from there. It starts again the next time you log in.

            To start it sooner, run this in Terminal:
            \(InstallSource.restartCommand)

            To switch it off for a while, use Pause routing instead.
            """
        alert.addButton(withTitle: "Copy Command and Quit")
        alert.addButton(withTitle: "Quit")
        alert.addButton(withTitle: "Cancel")
        NSApp.activate(ignoringOtherApps: true)
        switch alert.runModal() {
        case .alertFirstButtonReturn:
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(InstallSource.restartCommand, forType: .string)
            NSApp.terminate(nil)
        case .alertSecondButtonReturn:
            NSApp.terminate(nil)
        default:
            return
        }
    }

    @objc func showPlayKeyHelp() {
        let running = Set(NSWorkspace.shared.runningApplications.compactMap(\.bundleIdentifier))
        let alert = NSAlert()
        alert.messageText = "Why the play key did nothing"
        alert.informativeText = PlayKeyHelp.message(openBrowsers: PlayKeyHelp.openBrowsers(runningIDs: running))
        alert.addButton(withTitle: "Got it")
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }

    @objc func askForCustomSite() {
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 280, height: 24))
        field.placeholderString = "https://example.com"
        field.stringValue = defaults.string(forKey: "customURL") ?? ""
        field.setAccessibilityLabel("Website address")
        let alert = NSAlert()
        alert.messageText = "Website to open on play"
        alert.informativeText = "\(appName) opens this address in your default browser. It cannot start playback there. Leave it empty to remove the custom website."
        alert.accessoryView = field
        alert.addButton(withTitle: "Save")
        alert.addButton(withTitle: "Cancel")
        alert.window.initialFirstResponder = field
        NSApp.activate(ignoringOtherApps: true)
        guard alert.runModal() == .alertFirstButtonReturn else { return }

        let text = field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty {
            if preferredID == customSite?.id { preferredID = nil }
            defaults.removeObject(forKey: "customURL")
            return
        }
        guard let url = SiteURL.normalise(text) else {
            let problem = NSAlert()
            problem.alertStyle = .warning
            problem.messageText = "That doesn't look like a web address"
            problem.informativeText = "Enter an address such as https://music.youtube.com. Nothing was changed."
            problem.runModal()
            return
        }
        defaults.set(url.absoluteString, forKey: "customURL")
        preferredID = customSite?.id
    }

    @objc func openAppleMusic() {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.Music") else { return }
        allowMusic = true
        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration()) { [weak self] _, error in
            if error != nil { DispatchQueue.main.async { self?.allowMusic = false } }
        }
    }

    @objc func toggleLoginItem() {
        do {
            if SMAppService.mainApp.status == .enabled { try SMAppService.mainApp.unregister() }
            else { try SMAppService.mainApp.register() }
        } catch {
            let alert = NSAlert(error: error)
            alert.messageText = "Could not change the login setting"
            NSApp.activate(ignoringOtherApps: true)
            alert.runModal()
        }
    }
}
