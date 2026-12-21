import CoreLocation
import Foundation
import SwiftData

// [REQ-8] SwiftData: a saved scan with its photo, results and GPS position
@Model
final class ScanRecord {
    @Attribute(.unique) var id: UUID
    /// Stored as the raw string so `#Predicate` can filter on it.
    var kindRaw: String
    var organ: Organ
    var createdAt: Date
    /// Photos can be large, so SwiftData may keep them outside the database file.
    @Attribute(.externalStorage) var imageData: Data
    var latitude: Double?
    var longitude: Double?
    var matches: [IdentificationMatch]
    var isFavorite: Bool
    /// The default value lets SwiftData add this column to stores saved by earlier versions.
    var notes: String = ""
    /// The AI analysis; empty until it has been written.
    var analysis: [AnalysisSection] = []
    /// True when the result came from bundled mock data instead of Pl@ntNet.
    var usedMock: Bool

    init(
        kind: ScanKind,
        organ: Organ,
        imageData: Data,
        matches: [IdentificationMatch],
        latitude: Double? = nil,
        longitude: Double? = nil,
        usedMock: Bool,
        createdAt: Date = .now
    ) {
        self.id = UUID()
        self.kindRaw = kind.rawValue
        self.organ = organ
        self.createdAt = createdAt
        self.imageData = imageData
        self.latitude = latitude
        self.longitude = longitude
        self.matches = matches
        self.isFavorite = false
        self.usedMock = usedMock
    }

    var kind: ScanKind { ScanKind(rawValue: kindRaw) ?? .plant }

    /// Where the scan was taken, if location was available when it was saved.
    var coordinate: CLLocationCoordinate2D? {
        guard let latitude, let longitude else { return nil }
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var topMatch: IdentificationMatch? { matches.max { $0.score < $1.score } }

    var finding: ScanFinding {
        guard kind == .disease else { return .plant }
        return topMatch?.isUncertain == false ? .disease : .uncertainDisease
    }
}
