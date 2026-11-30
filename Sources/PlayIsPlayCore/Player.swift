import Foundation

/// Somewhere the play key can be sent: a desktop app or a website.
public struct Player: Equatable, Sendable {
    public let name: String
    /// Desktop app, identified by bundle ID. nil for websites.
    public let bundleID: String?
    /// Website opened in the default browser. nil for apps.
    public let webURL: URL?
    /// AppleScript that returns true if already playing, otherwise starts playback and returns false.
    /// nil means we can only open the target, not start playback.
    public let playScript: String?

    public static func app(_ name: String, _ bundleID: String, playScript: String? = nil) -> Player {
        Player(name: name, bundleID: bundleID, webURL: nil, playScript: playScript)
    }

    public static func web(_ name: String, _ url: URL) -> Player {
        Player(name: name, bundleID: nil, webURL: url, playScript: nil)
    }

    /// Stable key stored in preferences.
    public var id: String { bundleID ?? "web:\(webURL?.absoluteString ?? "")" }
    public var isWebsite: Bool { webURL != nil }
}
