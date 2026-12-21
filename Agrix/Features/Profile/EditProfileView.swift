import PhotosUI
import SwiftData
import SwiftUI

// [REQ-8] SwiftData: edit the local profile
struct EditProfileView: View {
    let profile: UserProfile
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var phone = ""
    @State private var photo: Data?
    @State private var pickedItem: PhotosPickerItem?
    @State private var photoFailed = false
    @ScaledMetric(relativeTo: .title3) private var avatarSize = 96

    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        Form {
            Group {
                Section {
                    ProfileAvatar(photo: photo, name: name, size: avatarSize)
                        .frame(maxWidth: .infinity)
                        .listRowSeparator(.hidden)
                    PhotosPicker(selection: $pickedItem, matching: .images) {
                        Label(photo == nil ? "Choose a profile photo" : "Change profile photo", systemImage: "photo.on.rectangle")
                    }
                    if photo != nil {
                        Button("Remove profile photo", systemImage: "trash", role: .destructive) { photo = nil }
                            .foregroundStyle(Color.agrixError)
                    }
                    if photoFailed {
                        Label("That photo could not be opened. Try another one.", systemImage: "exclamationmark.triangle")
                            .foregroundStyle(Color.agrixError)
                    }
                }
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
                    profile.photo = photo
                    modelContext.saveNow()
                    dismiss()
                }
                .disabled(trimmedName.isEmpty)
            }
        }
        .onAppear {
            name = profile.displayName
            phone = profile.phone
            photo = profile.photo
        }
        .onChange(of: pickedItem) { _, item in
            guard let item else { return }
            Task { await load(item) }
        }
    }

    private func load(_ item: PhotosPickerItem) async {
        defer { pickedItem = nil }
        if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data),
           let jpeg = await ImagePreparer.jpegData(from: image, maxDimension: 512) {
            photo = jpeg
            photoFailed = false
        } else {
            photoFailed = true
        }
    }
}
