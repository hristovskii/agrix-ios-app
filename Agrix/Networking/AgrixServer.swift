import Foundation

/// The optional Agrix server (separate repo), which keeps the Pl@ntNet key out of the app.
/// It has the same paths and JSON as Pl@ntNet.
enum AgrixServer {
    /// The simulator shares the Mac's localhost; a real iPhone does not.
    static let baseURL = URL(string: "http://localhost:8080/")!

    enum Mode: String, Decodable {
        case live
        /// The server runs without a Pl@ntNet key and returns sample data.
        case demo
        case unreachable
    }

    private struct Health: Decodable {
        let mode: Mode
    }

    static func currentMode() async -> Mode {
        var request = URLRequest(url: baseURL.appending(path: "health"))
        request.timeoutInterval = 2
        return (try? await APIClient().send(request, as: Health.self).mode) ?? .unreachable
    }
}
