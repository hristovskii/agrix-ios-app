import SwiftUI

struct ProfileView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView("Profile", systemImage: "person.crop.circle", description: Text("Your profile and settings."))
                .navigationTitle("Profile")
                .background(Color.agrixBackground)
        }
    }
}
