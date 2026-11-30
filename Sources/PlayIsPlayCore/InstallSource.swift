import Foundation

public enum InstallSource {
    /// True when the app runs from a Homebrew location. Those paths change on every upgrade,
    /// so login launch is handled by `brew services` rather than the in-app toggle.
    public static func isHomebrew(bundlePath: String) -> Bool {
        ["/Cellar/", "/opt/homebrew/", "/usr/local/opt/"].contains { bundlePath.contains($0) }
    }
}
