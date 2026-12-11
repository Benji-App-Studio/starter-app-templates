import SwiftUI

/// The daily time goal and the goals written in onboarding. The time sets how many lines a
/// practice session has; the words close each session.
struct GoalsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var goals = ""
    @State private var minutes = "1"
    @State private var saved = 0

    private let limit = OnboardingConfig.goalsLimit

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Time each day")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Picker("Time each day", selection: $minutes) {
                        Text("1 min").tag("1")
                        Text("3 min").tag("3")
                        Text("10 min").tag("10")
                    }
                    .pickerStyle(.segmented)
                    Text("A practice session is \(lines) lines.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .contentTransition(.numericText())
                        .animation(Motion.quick, value: minutes)
                }
                VStack(alignment: .trailing, spacing: Theme.Spacing.xs) {
                    Text("Your goals right now")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    TextField("I want to…", text: $goals, axis: .vertical)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(5...8)
                        .padding(Theme.Spacing.md)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    Text("\(goals.count)/\(limit)")
                        .font(Theme.Typeface.caption)
                        .monospacedDigit()
                        .foregroundStyle(Theme.muted)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.background)
        .navigationTitle("Goals")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Save", action: save)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.background)
        }
        .onAppear {
            goals = model.profile.goals
            minutes = model.profile.minutes ?? "1"
        }
        .onChange(of: goals) { _, new in
            if new.count > limit { goals = String(new.prefix(limit)) }
        }
        .sensoryFeedback(.selection, trigger: minutes)
        .sensoryFeedback(.success, trigger: saved)
    }

    private var lines: Int {
        var profile = Profile()
        profile.minutes = minutes
        return profile.practiceLength
    }

    private func save() {
        model.profile.goals = goals.trimmingCharacters(in: .whitespacesAndNewlines)
        model.profile.minutes = minutes
        saved += 1
        dismiss()
    }
}
