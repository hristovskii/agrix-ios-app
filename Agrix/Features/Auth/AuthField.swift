import SwiftUI

/// Text field with a visible label above it (placeholders alone vanish while typing).
struct AuthField: View {
    let label: LocalizedStringKey
    @Binding var text: String
    var contentType: UITextContentType?
    var keyboard: UIKeyboardType = .default
    var isSecure = false
    @State private var isRevealed = false

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(label)
                .font(.agrixLabel)
                .foregroundStyle(Color.agrixTextPrimary)
                .accessibilityHidden(true)
            HStack {
                Group {
                    // No placeholder: the label above already says what goes here.
                    if isSecure && !isRevealed {
                        SecureField("", text: $text)
                    } else {
                        TextField("", text: $text)
                    }
                }
                .accessibilityLabel(label)
                .font(.agrixBody)
                .textContentType(contentType)
                .keyboardType(keyboard)
                .textInputAutocapitalization(keyboard == .emailAddress || isSecure ? .never : .words)
                .autocorrectionDisabled()

                if isSecure {
                    Button {
                        isRevealed.toggle()
                    } label: {
                        Image(systemName: isRevealed ? "eye.slash" : "eye")
                            .foregroundStyle(Color.agrixTextSecondary)
                    }
                    .accessibilityLabel(isRevealed ? "Hide password" : "Show password")
                }
            }
            .padding(Spacing.md)
            .background(Color.agrixSurface, in: RoundedRectangle(cornerRadius: Radius.md))
            .overlay(RoundedRectangle(cornerRadius: Radius.md).stroke(Color.agrixDivider))
        }
    }
}
