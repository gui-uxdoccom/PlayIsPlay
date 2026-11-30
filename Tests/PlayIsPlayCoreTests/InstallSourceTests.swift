import Testing
@testable import PlayIsPlayCore

@Suite struct InstallSourceTests {
    @Test(arguments: ["/opt/homebrew/opt/playisplay/PlayIsPlay.app",
                      "/opt/homebrew/Cellar/playisplay/0.1.0/PlayIsPlay.app",
                      "/usr/local/Cellar/playisplay/0.1.0/PlayIsPlay.app",
                      "/usr/local/opt/playisplay/PlayIsPlay.app"])
    func detectsHomebrewInstalls(_ path: String) {
        #expect(InstallSource.isHomebrew(bundlePath: path))
    }

    @Test(arguments: ["/Applications/PlayIsPlay.app", "/Users/someone/Downloads/PlayIsPlay.app",
                      "/Users/someone/Projects/PlayIsPlay/dist/PlayIsPlay.app"])
    func ordinaryInstallsAreNotHomebrew(_ path: String) {
        #expect(!InstallSource.isHomebrew(bundlePath: path))
    }
}
