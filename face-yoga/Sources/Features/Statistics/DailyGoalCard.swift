import SwiftUI

/// "Daily Goal 2/3": a progress line and the three tasks. Tapping a task goes to where it is done.
struct DailyGoalCard: View {
    struct Task: Identifiable {
        var id: String { title }
        let title: String
        let symbol: String
        let tint: Tint
        let isDone: Bool
        let action: () -> Void
    }

    let tasks: [Task]
    @State private var isOpen = true
    @Environment(\.dynamicTypeSize) private var typeSize

    private var done: Int { tasks.filter(\.isDone).count }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Button { withAnimation(Motion.quick) { isOpen.toggle() } } label: {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
                    Text("Daily Goal").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                    Text("\(done)/\(tasks.count)")
                        .font(Theme.Typeface.callout.monospacedDigit())
                        .foregroundStyle(Theme.muted)
                        .contentTransition(.numericText())
                    Spacer()
                    Image(systemName: "chevron.up")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .rotationEffect(.degrees(isOpen ? 0 : 180))
                }
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityValue(isOpen ? "Expanded" : "Collapsed")
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.track)
                    Capsule().fill(Theme.accent)
                        .frame(width: max(Theme.Size.progressBar, proxy.size.width * Double(done) / Double(max(tasks.count, 1))))
                }
            }
            .frame(height: Theme.Size.progressBar)
            .animation(Motion.value, value: done)
            .accessibilityHidden(true)
            if isOpen {
                VStack(spacing: Theme.Spacing.xs) {
                    ForEach(tasks) { task in
                        Button(action: task.action) {
                            HStack(spacing: Theme.Spacing.sm) {
                                // At large text sizes the tinted row says enough: the name gets
                                // the width so it never breaks inside a word.
                                if !typeSize.isAccessibilitySize {
                                    Image(systemName: task.symbol)
                                        .foregroundStyle(task.tint.ink)
                                        .frame(width: Theme.Size.icon)
                                        .accessibilityHidden(true)
                                }
                                Text(task.title)
                                    .font(Theme.Typeface.callout)
                                    .foregroundStyle(Theme.ink)
                                    .multilineTextAlignment(.leading)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Image(systemName: task.isDone ? "checkmark.seal.fill" : "circle")
                                    .foregroundStyle(task.isDone ? Theme.accent : Theme.muted)
                                    .contentTransition(.symbolEffect(.replace))
                                    .dynamicTypeSize(...Theme.denseTypeLimit)
                            }
                            .padding(.horizontal, Theme.Spacing.sm)
                            .padding(.vertical, Theme.Spacing.xs)
                            .frame(minHeight: Theme.Size.tapTarget + Theme.Spacing.xxs)
                            .background(task.tint.color, in: .rect(cornerRadius: Theme.Radius.small))
                            .contentShape(.rect(cornerRadius: Theme.Radius.small))
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityValue(task.isDone ? "Done" : "Not done")
                    }
                }
                .transition(.opacity)
            }
        }
        .card()
        .sensoryFeedback(.success, trigger: done) { old, new in new > old }
    }
}
