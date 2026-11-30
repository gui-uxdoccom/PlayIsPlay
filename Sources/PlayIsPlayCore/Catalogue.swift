import Foundation

/// The players PlayIsPlay knows about.
public enum Catalogue {
    /// Verified: Spotify (ID and scripting) and Amazon Music (ID, from its Homebrew cask).
    /// The remaining IDs are best-effort and still need checking against real installs.
    public static let apps: [Player] = [
        .app("Spotify", "com.spotify.client", playScript: """
            tell application id "com.spotify.client"
                if player state is playing then return true
                play
                return false
            end tell
            """),
        .app("Amazon Music", "com.amazon.music"),
        .app("Deezer", "com.deezer.deezer-desktop"),
        .app("TIDAL", "com.tidal.desktop"),
        .app("Plexamp", "tv.plex.plexamp"),
        .app("Qobuz", "com.qobuz.QobuzDesktop"),
        .app("YouTube Music (desktop)", "com.github.th-ch.youtube-music"),
    ]

    public static let sites: [Player] = [
        .web("YouTube Music", URL(string: "https://music.youtube.com")!),
        .web("Amazon Music", URL(string: "https://music.amazon.com")!),
    ]

    /// Launches of these apps are intercepted.
    public static let appleMusicIDs: Set<String> = ["com.apple.Music", "com.apple.iTunes"]
}
