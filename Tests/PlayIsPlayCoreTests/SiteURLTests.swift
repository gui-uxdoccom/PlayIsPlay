import Foundation
import Testing
@testable import PlayIsPlayCore

@Suite struct SiteURLTests {
    @Test func addsHTTPSToBareHost() {
        #expect(SiteURL.normalise("music.youtube.com")?.absoluteString == "https://music.youtube.com")
    }

    @Test func keepsFullAddressAndTrimsSpaces() {
        #expect(SiteURL.normalise("  http://listen.example.org/radio?x=1 \n")?.absoluteString
                == "http://listen.example.org/radio?x=1")
    }

    @Test(arguments: ["", "   ", "javascript:alert(1)", "file:///etc/hosts", "ftp://music.example.com",
                      "localhost", "not a url", "https://", "spotify:track:123"])
    func rejectsAnythingThatIsNotAWebAddress(_ input: String) {
        #expect(SiteURL.normalise(input) == nil)
    }

    @Test func customSiteIsNamedAfterItsHost() {
        let site = SiteURL.customSite(from: "https://listen.example.org/radio")
        #expect(site?.name == "listen.example.org")
        #expect(site?.webURL?.absoluteString == "https://listen.example.org/radio")
        #expect(site?.isWebsite == true)
    }

    @Test func customSiteIsNilForMissingOrBrokenStoredValue() {
        #expect(SiteURL.customSite(from: nil) == nil)
        #expect(SiteURL.customSite(from: "file:///etc/hosts") == nil)
    }
}
