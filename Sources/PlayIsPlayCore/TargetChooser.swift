import Foundation

/// Decides where the play key goes.
///
/// An explicit choice always wins. On Automatic (no choice, or the chosen player is gone):
/// a running app (last used first), else the last used app, else the first installed one.
/// Websites are never picked automatically, so with no app installed the result is nil
/// and Apple Music is left alone.
public func chooseTarget(preferredID: String?, lastUsedID: String?, installedApps: [Player],
                         runningIDs: Set<String>, sites: [Player]) -> Player? {
    if let preferredID, let chosen = (installedApps + sites).first(where: { $0.id == preferredID }) {
        return chosen
    }
    let lastUsed = installedApps.first { $0.id == lastUsedID }
    let running = installedApps.filter { runningIDs.contains($0.id) }
    if let lastUsed, running.contains(lastUsed) { return lastUsed }
    return running.first ?? lastUsed ?? installedApps.first
}
