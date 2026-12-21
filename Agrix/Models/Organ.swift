import Foundation

/// The plant part in the photo. Raw values are the `organs` values Pl@ntNet accepts.
nonisolated enum Organ: String, Codable, CaseIterable, Identifiable, Sendable {
    case auto
    case leaf
    case flower
    case fruit
    case bark

    var id: Self { self }

    var title: String {
        switch self {
        case .auto: String(localized: "Auto")
        case .leaf: String(localized: "Leaf")
        case .flower: String(localized: "Flower")
        case .fruit: String(localized: "Fruit")
        case .bark: String(localized: "Bark")
        }
    }
}
