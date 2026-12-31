import SwiftUI

/// "Before you start": a few safety and comfort tips, shown before your first class. Settings can bring
/// them back.
struct ClassTipsSheet: View {
    let onStart: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    /// The height of the tips and the button, so the sheet is as high as its words.
    @State private var height: CGFloat = 480
    @ScaledMetric(relativeTo: .body) private var iconWidth = 28.0

    private let tips: [(String, String)] = [
        ("wind", "Breathe slowly. Stretch to a gentle pull, never to pain."),
        ("speaker.wave.2", "Noa talks you through each pose, and her words are on screen too. You choose how much she says."),
        ("timer", "You get time to move into each pose. The clock starts when the hold does."),
        ("cross.case", "If you have an injury or a health condition, check with a professional first."),
    ]

    var body: some View {
        // Scrolls at large text sizes; Start stays pinned and reachable.
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Before you start")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(tips, id: \.1) { tip in
                        Label {
                            Text(tip.1).foregroundStyle(Theme.ink).fixedSize(horizontal: false, vertical: true)
                        } icon: {
                            Image(systemName: tip.0)
                                .foregroundStyle(Theme.accent)
                                .frame(width: iconWidth)
                                .accessibilityHidden(true)
                        }
                        .font(Theme.Typeface.body)
                    }
                }
            }
            .padding(Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 + Theme.Size.primaryButton + Theme.Spacing.xl }
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Start", action: onStart)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.sm)
            .background(Theme.background)
        }
        .background(Theme.background)
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.height(height), .large])
        .presentationDragIndicator(.visible)
    }
}
