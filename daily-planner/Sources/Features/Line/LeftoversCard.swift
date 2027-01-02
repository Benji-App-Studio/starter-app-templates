import SwiftUI

/// The first thing in the morning: what still hangs from the days before. Nobody has to hunt for it.
struct LeftoversCard: View {
    let tasks: [PlannerTask]
    let today: Date
    let onToday: (PlannerTask) -> Void
    let onBasket: (PlannerTask) -> Void
    let onLetGo: (PlannerTask) -> Void
    let onLater: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(tasks.count == 1 ? "One thing still hangs" : "\(tasks.count) things still hang")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("From the days before. Where do they go?")
                        .font(Theme.Typeface.subheadline)
                        .foregroundStyle(Theme.secondary)
                }
                Spacer(minLength: 0)
                SheetCloseButton(action: onLater).accessibilityLabel("Ask me tomorrow")
            }
            ForEach(tasks) { task in
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                        Image(systemName: task.symbol)
                            .foregroundStyle(task.color.sign)
                            .accessibilityHidden(true)
                        Text(task.title).foregroundStyle(Theme.ink)
                        Spacer(minLength: 0)
                        if let day = task.day {
                            Text(TimeText.day(day, today: today)).foregroundStyle(Theme.secondary)
                        }
                    }
                    .font(Theme.Typeface.subheadline.weight(.semibold))
                    FlowLayout {
                        answer("Today", "on \(task.title)") { onToday(task) }
                        answer("Basket", "for \(task.title)") { onBasket(task) }
                        answer("Let go", "of \(task.title)") { onLetGo(task) }
                    }
                }
                .padding(Theme.Spacing.sm)
                .background(task.color.cloth.opacity(0.55), in: .rect(cornerRadius: Theme.Radius.control))
                .transition(.asymmetric(insertion: .identity, removal: reduceMotion ? .opacity : .move(edge: .trailing).combined(with: .opacity)))
            }
        }
        .card()
    }

    private func answer(_ title: String, _ more: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.subheadline.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.target)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.chip))
        }
        .buttonStyle(PressStyle(scale: 0.95))
        .accessibilityLabel("\(title) \(more)")
    }
}
