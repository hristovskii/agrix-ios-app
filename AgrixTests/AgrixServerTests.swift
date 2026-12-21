import Foundation
import Testing
@testable import Agrix

@MainActor
struct AgrixServerTests {
    private func makeContainer(server: AgrixServer.Mode, useServer: Bool = true, useMock: Bool = false) -> AppContainer {
        let settings = SettingsStore(defaults: UserDefaults(suiteName: "AgrixServerTests.\(UUID().uuidString)")!)
        settings.useAgrixServer = useServer
        settings.useMockServices = useMock
        return AppContainer(settings: settings, checkServer: { server })
    }

    @Test func serverIsOffByDefault() {
        let settings = SettingsStore(defaults: UserDefaults(suiteName: "AgrixServerTests.\(UUID().uuidString)")!)
        #expect(!settings.useAgrixServer)
    }

    @Test func liveServerGivesRealResults() async {
        let container = makeContainer(server: .live)
        #expect(await container.identificationSource() == .server(isDemo: false))
        #expect(container.scanNotice == nil)
    }

    @Test func demoServerIsLabelledAsDemoData() async {
        let container = makeContainer(server: .demo)
        let source = await container.identificationSource()
        #expect(source == .server(isDemo: true))
        #expect(source.isDemo)
        #expect(container.scanNotice != nil)
    }

    @Test func stoppedServerFallsBackToBundledData() async throws {
        let container = makeContainer(server: .unreachable)
        let source = await container.identificationSource()
        #expect(source == .bundled)
        #expect(source.isDemo)
        #expect(container.scanNotice?.contains("not running") == true)
    }

    @Test func demoDataSettingWinsOverTheServer() async {
        let container = makeContainer(server: .live, useMock: true)
        #expect(await container.identificationSource() == .bundled)
        #expect(container.scanNotice == nil)
    }

    @Test func requestToTheServerCarriesNoKey() throws {
        let request = PlantNetRequest.make(
            baseURL: AgrixServer.baseURL.appending(path: "v2/"), path: "identify/all", apiKey: nil, image: Data(), organ: .leaf
        )
        let url = try #require(request.url)
        #expect(url.absoluteString.hasPrefix("http://localhost:8080/v2/identify/all?"))
        #expect(!url.absoluteString.contains("api-key"))
    }
}
