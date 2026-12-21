import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView("Home", systemImage: "house", description: Text("Weather, disease risk and your recent scans will appear here."))
                .navigationTitle("Home")
                .background(Color.agrixBackground)
        }
    }
}
