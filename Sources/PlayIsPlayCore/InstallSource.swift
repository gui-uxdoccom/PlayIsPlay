import Foundation

public enum InstallSource {
    /// True when the app runs from a Homebrew location. Those paths change on every upgrade,
    /// so login launch is handled by `brew services` rather than the in-app toggle.
    public static func isHomebrew(bundlePath: String) -> Bool {
        ["/Cellar/", "/opt/homebrew/", "/usr/local/opt/"].contains { bundlePath.contains($0) }
    }

    /// Brings a Homebrew install back after it was quit. "start" fails while the service is
    /// registered but stopped, which is exactly the state a menu quit leaves behind.
    public static let restartCommand = "brew services restart playisplay"
}
