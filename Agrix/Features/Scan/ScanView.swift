import SwiftUI

struct ScanView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView("Scan", systemImage: "camera.viewfinder", description: Text("Identify a plant or check it for disease."))
                .navigationTitle("Scan")
                .background(Color.agrixBackground)
        }
    }
}
