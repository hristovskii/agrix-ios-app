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
            Group {
                Section {
                    LabeledContent("Name") {
                        TextField("Name", text: $name, prompt: Text(""))
                            .textContentType(.name)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Phone") {
                        TextField("Phone", text: $phone, prompt: Text(""))
                            .textContentType(.telephoneNumber)
                            .keyboardType(.phonePad)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Email", value: profile.email)
                } footer: {
                    Text("The email is your sign-in name and cannot be changed.")
                        .foregroundStyle(Color.agrixTextSecondary)
                }
            }
            .listRowBackground(Color.agrixSurface)
        }
        .font(.agrixBody)
        // Row values (LabeledContent) use the secondary style; the system grey fails AA here.
        .foregroundStyle(Color.agrixTextPrimary, Color.agrixTextSecondary)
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
