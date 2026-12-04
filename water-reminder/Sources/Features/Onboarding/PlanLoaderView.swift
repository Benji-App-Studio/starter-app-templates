import SwiftUI

/// After the quiz: dots circling the character while three bars fill in turn, then the paywall.
struct PlanLoaderView: View {
    let onDone: () -> Void

    @Environment(HydrationSettings.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: [Double] = [0, 0, 0]
    @State private var finished = false

    private let labels = ["Reading your answers", "Tuning your daily goal", "Getting your friend ready"]

    var body: some View {
        VStack(spacing: Theme.Spacing.section) {
            Spacer()
            ZStack {
                DotRing(moving: settings.animations && !reduceMotion)
                    .frame(width: Theme.Size.loaderRing, height: Theme.Size.loaderRing)
                Image("pip-face")
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.loaderFace * 1.4)
            }
            .accessibilityHidden(true)
            Text("Creating your plan")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
            VStack(spacing: Theme.Spacing.md) {
                ForEach(labels.indices, id: \.self) { index in
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        HStack {
                            Text(labels[index]).font(Theme.Typeface.subheadline.weight(.semibold)).foregroundStyle(Theme.ink)
                            Spacer()
                            Text("\(Int(progress[index] * 100))%")
                                .font(Theme.Typeface.subheadline)
                                .monospacedDigit()
                                .foregroundStyle(Theme.secondary)
                                .contentTransition(.numericText(value: progress[index]))
                        }
                        ProgressView(value: progress[index]).tint(Theme.accent)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            Spacer()
        }
        .task { await run() }
        .haptic(.success, trigger: finished, enabled: settings.haptics) { _, new in new }
    }

    private func run() async {
        for index in labels.indices {
            withAnimation(Motion.loaderBar) { progress[index] = 1 }
            try? await Task.sleep(for: .seconds(1.2))
        }
        finished = true
        try? await Task.sleep(for: .milliseconds(400))
        onDone()
    }
}
