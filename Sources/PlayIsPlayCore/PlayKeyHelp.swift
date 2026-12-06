import Foundation

/// Explains why a press of the play key may not have reached PlayIsPlay.
///
/// macOS sends the key to whichever app last played sound, very often a browser tab. Apple Music
/// is then never launched, so there is nothing to intercept. macOS does not let other apps ask
/// who holds the key, so the best we can do is name the browsers that are open.
public enum PlayKeyHelp {
    public static let browsers: [(name: String, bundleID: String)] = [
        ("Safari", "com.apple.Safari"),
        ("Google Chrome", "com.google.Chrome"),
        ("Firefox", "org.mozilla.firefox"),
        ("Microsoft Edge", "com.microsoft.edgemac"),
        ("Arc", "company.thebrowser.Browser"),
        ("Brave", "com.brave.Browser"),
        ("Opera", "com.operasoftware.Opera"),
        ("Vivaldi", "com.vivaldi.Vivaldi"),
    ]

    /// Names of known browsers among the running bundle IDs, in catalogue order.
    public static func openBrowsers(runningIDs: Set<String>) -> [String] {
        browsers.filter { runningIDs.contains($0.bundleID) }.map(\.name)
    }

    public static func message(openBrowsers: [String]) -> String {
        let general = """
            macOS sends the play key to whichever app played sound last. That is often a browser tab \
            with a video or music in it, even when it is paused. While that app holds the key, macOS \
            never opens Apple Music, so PlayIsPlay has nothing to redirect.
            """
        let fix: String
        switch openBrowsers.count {
        case 0:
            fix = "Quit the app that last played sound, then press play again."
        case 1:
            fix = "\(openBrowsers[0]) is open now. Close its tabs that have video or music (or quit it), then press play again."
        default:
            let list = openBrowsers.dropLast().joined(separator: ", ") + " and " + openBrowsers.last!
            fix = "\(list) are open now. Close their tabs that have video or music (or quit them), then press play again."
        }
        return general + "\n\n" + fix
    }
}
