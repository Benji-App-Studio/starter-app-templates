import SwiftUI

/// Your whole mat, large, with your status and how far the next one is. The button shares a picture of
/// the mat.
struct MatStatusCard: View {
    let sessions: [ClassSession]
    @Environment(\.dynamicTypeSize) private var typeSize

    private var points: Int { StretchStats(sessions: sessions).points }
    private var level: StatusLevel { StatusLevel.level(for: points) }

    private var next: String {
        guard !sessions.isEmpty else { return "Your loom is ready. Each class weaves one stripe, and its color is the kind of class." }
        guard let next = level.next else { return "The top status. Keep weaving." }
        let left = next.threshold - points
        return "\(left == 1 ? "1 point" : "\(left) points") to \(next.title). One point is one minute stretched."
    }

    private var progress: Double {
        guard let next = level.next else { return 1 }
        return Double(points - level.threshold) / Double(next.threshold - level.threshold)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            MyMat(history: MatHistory(sessions: sessions, limit: 40), height: 120)
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
                : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
            layout {
                Text(level.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                if !typeSize.isAccessibilitySize { Spacer() }
                Text(points == 1 ? "1 point" : "\(points) points")
                    .font(Theme.Typeface.headline)
                    .monospacedDigit()
                    .foregroundStyle(Theme.secondary)
                    .contentTransition(.numericText(value: Double(points)))
            }
            ProgressBar(value: progress)
            Text(next)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if !sessions.isEmpty {
                let picture = MatPicture(sessions: sessions)
                ShareLink(item: picture, preview: SharePreview("My mat", image: picture)) {
                    Label("Share my mat", systemImage: "square.and.arrow.up")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                        .background(Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.control))
                }
                .buttonStyle(PressStyle())
            }
        }
        .card()
    }
}
