import SwiftUI

struct ScanMapView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView("Map", systemImage: "map", description: Text("Your scans and nearby agro stores on a map."))
                .navigationTitle("Map")
                .background(Color.agrixBackground)
        }
    }
}
