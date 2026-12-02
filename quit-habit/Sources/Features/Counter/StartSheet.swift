import SwiftData
import SwiftUI

/// When did the person stop? Starts the first attempt from that moment.
struct StartSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var daysAgo = 0
    @State private var started = false

    private let columns = [GridItem(.flexible(), spacing: Theme.Spacing.xs), GridItem(.flexible(), spacing: Theme.Spacing.xs)]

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
                            .contentTransition(.numericText(value: Double(daysAgo)))
                    } label: {
                        Text("Or pick the day")
                            .foregroundStyle(Theme.ink)
                    }
                    .font(Theme.Typeface.label)
                }
                .animation(Motion.quick, value: daysAgo)

                PrimaryButton(title: "Start my counter", systemImage: "timer", isEnabled: !started, action: start)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Theme.Radius.panel)
        .sensoryFeedback(.success, trigger: started) { _, new in new }
    }

    private func start() {
        let startedAt = Date.now.addingTimeInterval(-Double(daysAgo) * DurationParts.day)
        CounterStore.startAttempt(at: startedAt, profile: model.profile, in: context)
        started = true
        dismiss()
    }
}
