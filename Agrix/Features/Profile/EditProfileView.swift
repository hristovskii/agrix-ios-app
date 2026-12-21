import SwiftData
import SwiftUI

// [REQ-8] SwiftData: edit the local profile
struct EditProfileView: View {
    let profile: UserProfile
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var phone = ""

    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        Form {
            Section {
                LabeledContent("Name") {
                    TextField("Name", text: $name)
                        .textContentType(.name)
                        .multilineTextAlignment(.trailing)
                }
                LabeledContent("Phone") {
                    TextField("Phone", text: $phone)
                        .textContentType(.telephoneNumber)
                        .keyboardType(.phonePad)
                        .multilineTextAlignment(.trailing)
                }
                LabeledContent("Email", value: profile.email)
            } footer: {
                Text("The email is your sign-in name and cannot be changed.")
            }
        }
        .font(.agrixBody)
        .scrollContentBackground(.hidden)
        .background(Color.agrixBackground)
        .navigationTitle("Edit profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    profile.displayName = trimmedName
                    profile.phone = phone.trimmingCharacters(in: .whitespaces)
                    modelContext.saveNow()
                    dismiss()
                }
                .disabled(trimmedName.isEmpty)
            }
        }
        .onAppear {
            name = profile.displayName
            phone = profile.phone
        }
    }
}
