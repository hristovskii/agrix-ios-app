import Foundation
import MapKit

/// A shop found near the map's visible area.
struct AgroStore: Identifiable {
    let id: String
    let name: String
    let coordinate: CLLocationCoordinate2D
}

// [REQ-1] Maps: find nearby agro and garden stores with MKLocalSearch
enum AgroStoreSearch {
    /// Apple Maps has no single "agro store" category, so two everyday phrasings are combined.
    private static let queries = ["agricultural supply", "garden center"]

    static func stores(in region: MKCoordinateRegion) async -> [AgroStore] {
        var found: [String: AgroStore] = [:]
        for query in queries {
            let request = MKLocalSearch.Request()
            request.naturalLanguageQuery = query
            request.region = region
            request.resultTypes = .pointOfInterest
            // MKLocalSearch throws when a query has no results; one empty query must not hide the other's.
            guard let response = try? await MKLocalSearch(request: request).start() else { continue }
            for item in response.mapItems {
                let coordinate = item.placemark.coordinate
                let name = item.name ?? String(localized: "Store")
                let id = "\(name)|\(coordinate.latitude)|\(coordinate.longitude)"
                found[id] = AgroStore(id: id, name: name, coordinate: coordinate)
            }
        }
        return found.values.sorted { $0.name < $1.name }
    }
}
