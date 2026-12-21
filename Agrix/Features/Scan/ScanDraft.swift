import Foundation

/// An identification result that has not been saved yet.
struct ScanDraft: Identifiable, Hashable {
    let id = UUID()
    let kind: ScanKind
    let organ: Organ
    /// The prepared JPEG that was sent for identification.
    let imageData: Data
    let matches: [IdentificationMatch]
    let usedMock: Bool

    // Identity is enough for navigation; hashing the photo bytes would be wasteful.
    static func == (lhs: ScanDraft, rhs: ScanDraft) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
