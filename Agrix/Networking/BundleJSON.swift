import Foundation

/// Decodes a JSON file shipped in the app bundle (mock responses and seed data).
enum BundleJSON {
    static func decode<T: Decodable>(_ type: T.Type, named name: String, bundle: Bundle = .main) throws -> T {
        // "crops_mk.json" is used instead of "crops.json" when the app runs in Macedonian.
        let translated = bundle.preferredLocalizations.first.flatMap {
            bundle.url(forResource: "\(name)_\($0)", withExtension: "json")
        }
        guard let url = translated ?? bundle.url(forResource: name, withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile, userInfo: [NSFilePathErrorKey: "\(name).json"])
        }
        return try JSONDecoder().decode(T.self, from: Data(contentsOf: url))
    }
}
