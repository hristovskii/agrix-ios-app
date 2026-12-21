import SwiftUI

/// A switch whose "on" colour keeps the white knob visible; the light green tint of dark mode does not.
struct AgrixToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Toggle(configuration)
            .tint(Color.agrixAccentFill)
    }
}
