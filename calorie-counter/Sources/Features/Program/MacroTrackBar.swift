import SwiftUI

/// The "tools to see your progress" sample: one bar split by macro share, each part labelled.
struct MacroTrackBar: View {
    private let parts: [(String, Int, Bool)] = [("Carbs", 45, true), ("Protein", 22, true), ("Fat", 25, false), ("Fiber", 8, true)]

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            GeometryReader { proxy in
                HStack(spacing: 4) {
                    ForEach(parts, id: \.0) { part in
                        VStack(spacing: Theme.Spacing.xxs) {
                            Text(part.0)
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.body)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                            Text("\(part.1)%")
                                .font(Theme.Typeface.caption.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity, minHeight: 28)
                                .background(part.2 ? Theme.leaf : Theme.over, in: .capsule)
                        }
                        .frame(width: max(36, (proxy.size.width - 12) * Double(part.1) / 100))
                    }
                }
            }
            .frame(height: 52)
            HStack(spacing: Theme.Spacing.md) {
                Label("On track", systemImage: "circle.fill").foregroundStyle(Theme.leaf)
                Label("Off track", systemImage: "circle.fill").foregroundStyle(Theme.over)
            }
            .font(Theme.Typeface.caption)
            .labelStyle(DotLabelStyle())
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Sample day: carbs, protein and fiber on track, fat off track.")
    }
}
