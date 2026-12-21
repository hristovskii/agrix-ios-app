import SwiftUI

// [REQ-5] Custom view: pulsing concentric rings and a rotating radar sweep, drawn and animated in code
struct ScanPulseView: View {
    private let ringCount = 3
    /// Seconds for one ring to grow from the centre to the edge.
    private let pulseDuration = 2.4
    /// Degrees per second for the sweep.
    private let sweepSpeed = 140.0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        // TimelineView redraws every frame; with reduce motion it is paused and shows one still frame.
        TimelineView(.animation(paused: reduceMotion)) { timeline in
            let time = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate
            ZStack {
                ForEach(0..<ringCount, id: \.self) { index in
                    let phase = ringPhase(at: time, index: index)
                    Circle()
                        .stroke(Color.agrixAccent, lineWidth: 3)
                        .scaleEffect(0.3 + 0.7 * phase)
                        .opacity(reduceMotion ? 0.5 : 1 - phase)
                }
                Circle()
                    .fill(
                        AngularGradient(
                            colors: [.clear, .clear, Color.agrixConfidence.opacity(0.55)],
                            center: .center
                        )
                    )
                    .rotationEffect(.degrees(time * sweepSpeed))
                    .opacity(reduceMotion ? 0 : 1)
                Circle()
                    .fill(Color.agrixButtonFill)
                    .frame(width: 64, height: 64)
                    .overlay {
                        Image(systemName: "leaf.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(.white)
                    }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Identifying, please wait")
        .accessibilityAddTraits(.updatesFrequently)
    }

    /// 0…1 progress of ring `index`; rings are evenly offset so one starts every third of a pulse.
    private func ringPhase(at time: TimeInterval, index: Int) -> Double {
        let offset = Double(index) / Double(ringCount)
        let phase = (time / pulseDuration + offset).truncatingRemainder(dividingBy: 1)
        return reduceMotion ? offset + 1 / Double(ringCount) : phase
    }
}

#Preview {
    ScanPulseView()
        .frame(width: 240)
        .padding()
}
