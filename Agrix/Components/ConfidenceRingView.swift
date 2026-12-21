import SwiftUI

// [REQ-5] Custom view: animated confidence ring (trimmed circle, angular gradient, counting percentage)
struct ConfidenceRingView: View {
    /// Confidence from 0 to 1.
    let score: Double
    var lineWidth: CGFloat = 7

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: Double = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.agrixDivider, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    // The gradient spans only the drawn arc, so it always ends in the full colour.
                    AngularGradient(
                        colors: [ringColor.opacity(0.45), ringColor],
                        center: .center,
                        startAngle: .zero,
                        endAngle: .degrees(360 * max(progress, 0.01))
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                // Start at 12 o'clock instead of 3 o'clock.
                .rotationEffect(.degrees(-90))
            CountingPercentText(value: progress)
                .font(.agrixLabel)
                .foregroundStyle(Color.agrixTextPrimary)
                .minimumScaleFactor(0.6)
                .padding(lineWidth)
        }
        .onAppear {
            if reduceMotion {
                progress = score
            } else {
                withAnimation(.easeOut(duration: 1.1)) { progress = score }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Confidence")
        .accessibilityValue("\(Int((score * 100).rounded())) percent")
    }

    /// Green for usable results, grey below the "uncertain" threshold.
    private var ringColor: Color {
        score < IdentificationMatch.uncertainThreshold ? .agrixTextMuted : .agrixConfidence
    }
}

/// A percentage label that counts up: SwiftUI interpolates `animatableData` on every frame of the animation.
private struct CountingPercentText: View, Animatable {
    var value: Double

    var animatableData: Double {
        get { value }
        set { value = newValue }
    }

    var body: some View {
        Text("\(Int((value * 100).rounded()))%")
            .monospacedDigit()
    }
}

#Preview {
    HStack(spacing: Spacing.lg) {
        ConfidenceRingView(score: 0.87).frame(width: 72, height: 72)
        ConfidenceRingView(score: 0.12).frame(width: 72, height: 72)
    }
    .padding()
}
