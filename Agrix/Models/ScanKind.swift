/// What a scan identified: the plant species, or a disease on it.
nonisolated enum ScanKind: String, Codable, CaseIterable, Sendable {
    case plant
    case disease

    var title: String {
        switch self {
        case .plant: "Plant ID"
        case .disease: "Disease ID"
        }
    }
}
