import CoreLocation
import Foundation

/// Scans saved at practically the same spot, shown as one pin so none hides another.
struct ScanPlace: Identifiable {
    let id: String
    let coordinate: CLLocationCoordinate2D
    /// Newest first; never empty.
    let scans: [ScanRecord]

    /// The most serious finding decides the pin.
    var finding: ScanFinding {
        let findings = scans.map(\.finding)
        if findings.contains(.disease) { return .disease }
        return findings.contains(.uncertainDisease) ? .uncertainDisease : .plant
    }

    static func group(_ scans: [ScanRecord]) -> [ScanPlace] {
        let located = scans.compactMap { scan in scan.coordinate.map { (scan, $0) } }
        // Four decimals is about 10 m, roughly the accuracy of a GPS fix.
        return Dictionary(grouping: located) { String(format: "%.4f,%.4f", $0.1.latitude, $0.1.longitude) }
            .map { key, members in
                ScanPlace(id: key, coordinate: members[0].1, scans: members.map(\.0).sorted { $0.createdAt > $1.createdAt })
            }
            .sorted { $0.id < $1.id }
    }
}
