import SwiftUI

extension View {
    /// For `ContentUnavailableView`: brand background, and the description in the brand grey
    /// (the system secondary grey is about 3.4:1 here, below AA).
    func agrixEmptyState() -> some View {
        foregroundStyle(Color.agrixTextPrimary, Color.agrixTextSecondary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.agrixBackground)
    }
}
