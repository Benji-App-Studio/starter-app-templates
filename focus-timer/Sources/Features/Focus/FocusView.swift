import SwiftData
import SwiftUI

/// The Focus tab: the dial, a label and Start. While a session runs the tab bar steps away, the
/// screen deepens and everything but the dial and Pause recedes.
struct FocusView: View {
    @Environment(AppModel.self) private var model
    @Environment(FocusPreferences.self) private var preferences
    @Environment(FocusTimer.self) private var timer
    @Query(sort: \FocusSession.endedAt, order: .reverse) private var sessions: [FocusSession]

    @State private var minutes: Int?
    @State private var label = ""
    @State private var starts = 0

    private var dialMinutes: Int { minutes ?? preferences.focusMinutes }

    private var suggestions: [String] {
        LabelSuggestions.suggested(
            purpose: model.answer(OnboardingConfig.QuestionID.purpose),
            recent: FocusView.recentLabels(sessions)
        )
    }

    var body: some View {
        let stats = FocusStats(sessions: sessions)
        VStack(spacing: 0) {
            FocusHeader(state: timer.state, today: stats.total(on: .now), goal: preferences.dailyGoal, streak: stats.streak(endingOn: .now))

            FocusDial(state: timer.state, minutes: dialMinutes) { minutes = $0 }
                .frame(maxWidth: Theme.Size.dialMax, maxHeight: Theme.Size.dialMax)
                .padding(.vertical, Theme.Spacing.xl)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            FocusControls(
                state: timer.state,
                minutes: dialMinutes,
                label: $label,
                suggestions: suggestions,
                onStart: start
            )
            .frame(minHeight: Theme.Size.controls, alignment: .bottom)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.md)
        .background(timer.state.isInSession ? Theme.deep : Theme.background)
        .animation(Motion.tint, value: timer.state.isInSession)
        .animation(Motion.step, value: timer.state.kind)
        .toolbarVisibility(timer.state.isInSession ? .hidden : .visible, for: .tabBar)
        .sensoryFeedback(.impact(weight: .medium), trigger: starts)
        .sensoryFeedback(trigger: timer.state.kind) { _, new in
            new == .done ? .success : nil
        }
        .onChange(of: preferences.focusMinutes) { _, new in
            // A new default in Settings moves an idle dial; a running session keeps its length.
            if timer.state == .idle { minutes = new }
        }
    }

    private func start() {
        let trimmed = label.trimmingCharacters(in: .whitespacesAndNewlines)
        let chosen = trimmed.isEmpty ? (suggestions.first ?? LabelSuggestions.fallback) : trimmed
        label = chosen
        starts += 1
        let length = dialMinutes
        Task { await timer.start(label: chosen, minutes: length) }
    }

    /// The user's own labels, most recently used first.
    private static func recentLabels(_ sessions: [FocusSession]) -> [String] {
        var seen = Set<String>()
        var labels: [String] = []
        for session in sessions where seen.insert(session.label).inserted {
            labels.append(session.label)
            if labels.count == LabelSuggestions.recentLimit { break }
        }
        return labels
    }
}
