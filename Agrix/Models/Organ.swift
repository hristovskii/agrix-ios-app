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
        self == .auto ? "Auto" : rawValue.capitalized
    }
}
