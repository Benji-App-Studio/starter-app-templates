import SwiftUI

/// "Before you start", shown before a class: a few safety and comfort tips, with Don't show this again.
struct ClassTipsSheet: View {
    let onStart: () -> Void
    @Environment(AppModel.self) private var model
    @State private var hideNextTime = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var iconWidth = 28.0

    private let tips: [(String, String)] = [
        ("wind", "Breathe slowly. Stretch to a gentle pull, never to pain."),
        ("speaker.wave.2", "Noa talks you through each pose. Turn your sound on, or read the cues on screen."),
        ("arrow.left.arrow.right", "Sided poses switch halfway. You will hear \"switch sides\" and feel a tap."),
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
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: Theme.Spacing.xs) {
                Button { hideNextTime.toggle() } label: {
                    HStack(spacing: Theme.Spacing.sm) {
                        CheckMark(isOn: hideNextTime, isSquare: true)
                        Text("Don't show this again")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                    }
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(hideNextTime ? .isSelected : [])
                .sensoryFeedback(.selection, trigger: hideNextTime)
                PrimaryButton(title: "Start") {
                    if hideNextTime { model.showsClassTips = false }
                    onStart()
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.sm)
            .background(Theme.background)
        }
        .background(Theme.background)
        // Tall enough for the tips at default sizes; full height once the text grows.
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.fraction(0.62), .large])
        .presentationDragIndicator(.visible)
    }
}
