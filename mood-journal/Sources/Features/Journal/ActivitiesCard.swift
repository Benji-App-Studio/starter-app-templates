import SwiftUI

/// "What have you been up to?": a centred card with the activity icons in four columns, and Save.
/// Shown with `floatingCard`.
struct ActivitiesCard: View {
    @Binding var selected: [String]
    let close: () -> Void
    @State private var picked: [String] = []

    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: 4)

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            FloatingCardHeader(title: "What have you\nbeen up to?", edit: nil)
            ScrollView {
                LazyVGrid(columns: columns, spacing: Theme.Spacing.md) {
                    ForEach(MoodConfig.activities) { activity in
                        let isOn = picked.contains(activity.id)
                        Button { toggle(activity.id) } label: {
                            VStack(spacing: Theme.Spacing.xxs) {
                                ActivityBadge(activity: activity, isOn: isOn, size: Theme.Size.activity)
                                Text(activity.title)
                                    .font(Theme.Typeface.caption)
                                    .foregroundStyle(isOn ? Theme.plum : Theme.secondary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.75)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel(activity.title)
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .overlay(alignment: .bottom) { FadeEdge() }
            FloatingCardButton(title: "Save") {
                selected = picked
                close()
            }
        }
        .animation(Motion.quick, value: picked)
        .sensoryFeedback(.selection, trigger: picked)
        .onAppear { picked = selected }
    }

    private func toggle(_ id: String) {
        if let index = picked.firstIndex(of: id) { picked.remove(at: index) } else { picked.append(id) }
    }
}
