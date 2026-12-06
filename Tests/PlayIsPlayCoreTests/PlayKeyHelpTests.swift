import Testing
@testable import PlayIsPlayCore

@Suite struct PlayKeyHelpTests {
    @Test func findsOpenBrowsersInCatalogueOrder() {
        let running: Set<String> = ["com.google.Chrome", "com.spotify.client", "com.apple.Safari"]
        #expect(PlayKeyHelp.openBrowsers(runningIDs: running) == ["Safari", "Google Chrome"])
    }

    @Test func noBrowsersGivesGeneralAdvice() {
        let text = PlayKeyHelp.message(openBrowsers: [])
        #expect(text.contains("Quit the app that last played sound"))
    }

    @Test func oneBrowserIsNamed() {
        #expect(PlayKeyHelp.message(openBrowsers: ["Google Chrome"]).contains("Google Chrome is open now."))
    }

    @Test func severalBrowsersAreListedReadably() {
        let text = PlayKeyHelp.message(openBrowsers: ["Safari", "Google Chrome", "Arc"])
        #expect(text.contains("Safari, Google Chrome and Arc are open now."))
    }

    @Test func restartCommandRestartsTheService() {
        // "start" fails once the service is registered but stopped; "restart" works in both states.
        #expect(InstallSource.restartCommand == "brew services restart playisplay")
    }
}
