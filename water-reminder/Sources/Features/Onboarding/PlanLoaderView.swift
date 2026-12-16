import SwiftUI

/// After the quiz: rings of dots around a winking Pip while three coloured bars fill one after
/// another, each with its percent beside it. Then the paywall.
struct PlanLoaderView: View {
    let onDone: () -> Void

    @Environment(HydrationSettings.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: [Double] = [0, 0, 0]
    @State private var finished = false

    private let rows: [(label: String, color: Color)] = [
        ("Reading your answers", Theme.accent),
        ("Tuning your daily goal", Theme.loaderDeep),
        ("Getting your friend ready", Theme.loaderPink),
    ]

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            ZStack {
                DotRing(moving: settings.animations && !reduceMotion)
                    .frame(width: Theme.Size.loaderRing, height: Theme.Size.loaderRing)
                Image(decorative: "pip-face")
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.loaderFace)
            }
            .accessibilityHidden(true)
            Spacer()
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                ForEach(rows.indices, id: \.self) { index in
                    row(index)
                }
            }
            .frame(maxWidth: Theme.Size.loaderBars + Theme.Size.loaderPercent + Theme.Spacing.sm)
            .padding(.horizontal, Theme.Spacing.section)
            Spacer()
        }
        .task { await run() }
        .haptic(.success, trigger: finished, enabled: settings.haptics) { _, new in new }
    }

    private func row(_ index: Int) -> some View {
        let color = rows[index].color
        return VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(rows[index].label)
                .font(Theme.Typeface.title3)
                .foregroundStyle(color)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: Theme.Spacing.sm) {
                Capsule()
                    .fill(color.opacity(0.16))
                    .overlay(alignment: .leading) {
                        GeometryReader { proxy in
                            Capsule()
                                .fill(color)
                                .frame(width: max(0, proxy.size.width * progress[index]))
                        }
                    }
                    .frame(height: Theme.Size.loaderBarHeight)
                PercentText(value: progress[index])
                    .font(Theme.Typeface.subheadline.weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(color)
                    .lineLimit(1)
                    .fixedSize()
                    .frame(minWidth: Theme.Size.loaderPercent, alignment: .leading)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func run() async {
        for index in rows.indices {
            withAnimation(Motion.loaderBar) { progress[index] = 1 }
            try? await Task.sleep(for: .seconds(1.2))
        }
        finished = true
        try? await Task.sleep(for: .milliseconds(400))
        onDone()
    }
}
