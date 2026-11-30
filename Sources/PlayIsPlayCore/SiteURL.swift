import Foundation

/// Validation for the user's custom website.
public enum SiteURL {
    /// Turns what the user typed into a web address, or nil if it is not one.
    /// Only http and https are accepted, and the host must contain a dot.
    public static func normalise(_ text: String) -> URL? {
        var text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !text.contains(" ") else { return nil }
        if !text.contains(":") { text = "https://" + text }
        guard let url = URL(string: text), let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              let host = url.host, host.contains("."), !host.hasPrefix("."), !host.hasSuffix(".")
        else { return nil }
        return url
    }

    /// The custom website as a player, from the value saved in preferences.
    public static func customSite(from stored: String?) -> Player? {
        guard let stored, let url = normalise(stored), let host = url.host else { return nil }
        return .web(host, url)
    }
}
