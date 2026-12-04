import SwiftUI

/// The fasting ring: a track, the accent arc for progress, and a stage icon at each stage's hour.
/// Icons already passed fill with the accent. The centre is yours.
struct StageRing<Center: View>: View {
    let progress: Double
    let goalHours: Int
    var size: CGFloat = Theme.Size.fastRing
    var reached = false
    @ViewBuilder let center: Center

    private var stroke: CGFloat { size > Theme.Size.cardRing ? Theme.Stroke.ring : Theme.Stroke.compactRing }
    private var showsStages: Bool { size > Theme.Size.cardRing }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.track, lineWidth: stroke)
            Circle()
                .trim(from: 0, to: max(0.001, min(progress, 1)))
                .stroke(reached ? Theme.success : Theme.accent, style: StrokeStyle(lineWidth: stroke, lineCap: .round))
                .rotationEffect(.degrees(-90))
            if showsStages {
                ForEach(FastStage.allCases, id: \.self) { stage in
                    stageIcon(stage)
                }
            }
            center
                .padding(stroke + Theme.Spacing.md)
        }
        .frame(width: size, height: size)
    }

    private func stageIcon(_ stage: FastStage) -> some View {
        let fraction = min(stage.startHour / Double(max(goalHours, 1)), 0.97)
        let angle = Angle.degrees(fraction * 360 - 90)
        let radius = size / 2
        let passed = progress >= fraction
        return Image(systemName: stage.symbol)
            .font(.caption.weight(.bold))
            .foregroundStyle(passed ? Theme.onAccent : Theme.muted)
            .frame(width: Theme.Size.stageIcon, height: Theme.Size.stageIcon)
            .background(passed ? (reached ? Theme.success : Theme.accent) : Theme.surface, in: .circle)
            .overlay(Circle().stroke(passed ? .clear : Theme.track, lineWidth: Theme.Stroke.selected))
            .offset(x: cos(angle.radians) * radius, y: sin(angle.radians) * radius)
            .accessibilityHidden(true)
    }
}
