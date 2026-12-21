import SwiftUI

struct LibraryView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView("Library", systemImage: "leaf", description: Text("Fruits and vegetables with care guides."))
                .navigationTitle("Library")
                .background(Color.agrixBackground)
        }
    }
}
