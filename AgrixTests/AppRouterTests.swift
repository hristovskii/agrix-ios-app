import Foundation
import Testing
@testable import Agrix

@MainActor
struct AppRouterTests {
    @Test func scanURLOpensTheScanOnHome() throws {
        let router = AppRouter()
        router.selectedTab = .map
        let id = UUID()

        #expect(router.open(url: try #require(URL(string: "agrix://scan/\(id.uuidString)"))))
        #expect(router.selectedTab == .home)
        #expect(router.homePath == [.history, .scan(id)])
    }

    @Test(arguments: ["agrix://scan/not-a-uuid", "agrix://crop/1", "https://example.com/scan/\(UUID().uuidString)"])
    func otherURLsAreIgnored(_ text: String) throws {
        let router = AppRouter()
        #expect(!router.open(url: try #require(URL(string: text))))
        #expect(router.homePath.isEmpty)
    }
}
