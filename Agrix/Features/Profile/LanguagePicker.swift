import SwiftUI

/// Chooses the app's language. iOS loads an app's texts at launch, so the choice applies after reopening it.
struct LanguagePicker: View {
    /// The key iOS itself reads and writes for an app's own language setting.
    private static let defaultsKey = "AppleLanguages"

    @State private var language = Bundle.main.preferredLocalizations.first ?? "en"
    @State private var showsReopenHint = false

    var body: some View {
        Picker("Language", selection: $language) {
            // Each language in its own words, so it can be found from the other one.
            Text(verbatim: "English").tag("en")
            Text(verbatim: "Македонски").tag("mk")
        }
        .onChange(of: language) { _, code in
            UserDefaults.standard.set([code], forKey: Self.defaultsKey)
            showsReopenHint = code != Bundle.main.preferredLocalizations.first
        }
        .alert("Reopen Agrix to change the language", isPresented: $showsReopenHint) {
            Button("OK") {}
        } message: {
            Text("Close Agrix in the app switcher, then open it again.")
        }
    }
}
