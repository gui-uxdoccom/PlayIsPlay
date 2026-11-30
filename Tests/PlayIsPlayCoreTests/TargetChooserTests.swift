import Foundation
import Testing
@testable import PlayIsPlayCore

private let spotify = Player.app("Spotify", "com.spotify.client")
private let amazon = Player.app("Amazon Music", "com.amazon.music")
private let deezer = Player.app("Deezer", "com.deezer.deezer-desktop")
private let youtube = Player.web("YouTube Music", URL(string: "https://music.youtube.com")!)

private func choose(preferred: String? = nil, lastUsed: String? = nil,
                    installed: [Player] = [spotify, amazon, deezer],
                    running: Set<String> = []) -> Player? {
    chooseTarget(preferredID: preferred, lastUsedID: lastUsed, installedApps: installed,
                 runningIDs: running, sites: [youtube])
}

@Suite struct TargetChooserTests {
    @Test func explicitAppChoiceWinsOverRunningApps() {
        #expect(choose(preferred: amazon.id, lastUsed: spotify.id, running: [spotify.id]) == amazon)
    }

    @Test func explicitWebsiteChoiceWins() {
        #expect(choose(preferred: youtube.id, running: [spotify.id]) == youtube)
    }

    @Test func uninstalledChoiceFallsBackToAutomatic() {
        #expect(choose(preferred: "com.gone.player", lastUsed: amazon.id) == amazon)
    }

    @Test func automaticPrefersRunningLastUsed() {
        #expect(choose(lastUsed: deezer.id, running: [spotify.id, deezer.id]) == deezer)
    }

    @Test func automaticPrefersRunningAppOverIdleLastUsed() {
        #expect(choose(lastUsed: deezer.id, running: [amazon.id]) == amazon)
    }

    @Test func automaticUsesLastUsedWhenNothingRuns() {
        #expect(choose(lastUsed: deezer.id) == deezer)
    }

    @Test func automaticUsesFirstInstalledWithNoHistory() {
        #expect(choose() == spotify)
    }

    @Test func automaticIgnoresLastUsedThatIsNoLongerInstalled() {
        #expect(choose(lastUsed: "com.gone.player", installed: [amazon]) == amazon)
    }

    @Test func automaticNeverPicksAWebsite() {
        #expect(choose(installed: []) == nil)
    }

    @Test func playerIDs() {
        #expect(spotify.id == "com.spotify.client")
        #expect(youtube.id == "web:https://music.youtube.com")
        #expect(youtube.isWebsite)
        #expect(!spotify.isWebsite)
    }

    @Test func catalogueIsConsistent() {
        let ids = (Catalogue.apps + Catalogue.sites).map(\.id)
        #expect(Set(ids).count == ids.count)
        #expect(Catalogue.apps.allSatisfy { !$0.isWebsite })
        #expect(Catalogue.sites.allSatisfy { $0.isWebsite })
        #expect(Catalogue.apps.first?.playScript != nil)   // Spotify, the one we can start
        #expect(Catalogue.appleMusicIDs.contains("com.apple.Music"))
    }
}
