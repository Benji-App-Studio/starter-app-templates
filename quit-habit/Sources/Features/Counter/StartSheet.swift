import SwiftData
import SwiftUI

/// When did the person stop? Starts the first attempt from that moment.
struct StartSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var daysAgo = 0
    @State private var started = false
    @State private var saveFailed = false

    /// Two quick picks a row; one at accessibility text sizes so the labels never shrink to fit.
    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: typeSize.isAccessibilitySize ? 1 : 2)
    }

    private var dayLabel: String {
        switch daysAgo {
        case 0: "Today"
        case 1: "1 day ago"
        default: "\(daysAgo) days ago"
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("When did you stop?")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    Text("The \(model.profile.habit.habit.freeLabel.lowercased()) counter starts from that moment.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }

                LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                    ForEach(StartPick.all) { pick in
                        StartPickButton(pick: pick, isSelected: pick.daysAgo == daysAgo) {
                            daysAgo = pick.daysAgo
                        }
                    }
                }

                Stepper(value: $daysAgo, in: 0...3_650) {
                    LabeledContent {
                        Text(dayLabel)
                            .monospacedDigit()
                            .contentTransition(reduceMotion ? .opacity : .numericText(value: Double(daysAgo)))
                    } label: {
                        Text("Or pick the day")
                            .foregroundStyle(Theme.ink)
                    }
                    .font(Theme.Typeface.label)
                }
                .animation(Motion.quick, value: daysAgo)

                VStack(spacing: Theme.Spacing.sm) {
                    if saveFailed {
                        FieldMessage(text: CounterStore.saveFailedMessage, isProblem: true)
                    }
                    PrimaryButton(title: "Start my counter", systemImage: "timer", isEnabled: !started, action: start)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Theme.Radius.card)
        .sensoryFeedback(.success, trigger: started) { _, new in new }
    }

    private func start() {
        let startedAt = Date.now.addingTimeInterval(-Double(daysAgo) * DurationParts.day)
        do {
            try CounterStore.startAttempt(at: startedAt, profile: model.profile, in: context)
            started = true
            dismiss()
        } catch {
            saveFailed = true
        }
    }
}
