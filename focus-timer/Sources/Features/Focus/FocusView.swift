import SwiftData
import SwiftUI

/// The Focus tab: the dial, a label and Start. While a session runs the tab bar steps away, the
/// screen deepens and everything but the dial and Pause recedes.
struct FocusView: View {
    @Environment(AppModel.self) private var model
    @Environment(FocusPreferences.self) private var preferences
    @Environment(FocusTimer.self) private var timer
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Query(sort: \FocusSession.endedAt, order: .reverse) private var sessions: [FocusSession]

    @State private var minutes: Int?
    @State private var label = ""
    @State private var starts = 0
    /// The first Start offers end-of-session alerts once; the session begins when the sheet closes.
    @State private var offersAlerts = false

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
            FocusHeader(
                state: timer.state,
                today: stats.total(on: .now),
                goal: preferences.dailyGoal,
                focusMinutes: preferences.focusMinutes,
                streak: stats.streak(endingOn: .now)
            )

            FocusDial(state: timer.state, minutes: dialMinutes) { minutes = $0 }
                // At accessibility text sizes the screen scrolls, so the dial needs a size of its own.
                .frame(
                    width: dynamicTypeSize.isAccessibilitySize ? Theme.Size.dialScrolling : nil,
                    height: dynamicTypeSize.isAccessibilitySize ? Theme.Size.dialScrolling : nil
                )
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
        .modifier(ScrollsWhenLarge(isOn: dynamicTypeSize.isAccessibilitySize))
        .background(timer.state.isInSession ? Theme.deep : Theme.background)
        .animation(Motion.tint, value: timer.state.isInSession)
        .animation(Motion.step, value: timer.state.kind)
        .toolbarVisibility(timer.state.isInSession ? .hidden : .visible, for: .tabBar)
        .sensoryFeedback(.impact(weight: .medium), trigger: starts)
        .sensoryFeedback(trigger: timer.state.kind) { _, new in
            new == .done ? .success : nil
        }
        .sheet(isPresented: $offersAlerts, onDismiss: begin) {
            AlertsPrompt()
        }
        .onChange(of: preferences.focusMinutes) { _, new in
            // A new default in Settings moves an idle dial; a running session keeps its length.
            if timer.state == .idle { minutes = new }
        }
    }

    private func start() {
        let trimmed = label.trimmingCharacters(in: .whitespacesAndNewlines)
        label = trimmed.isEmpty ? (suggestions.first ?? LabelSuggestions.fallback) : trimmed
        // The moment the phone goes down is when an alert matters, so that is when it is offered.
        if !preferences.alerts && !preferences.alertsOffered {
            offersAlerts = true
        } else {
            begin()
        }
    }

    /// Starts the session with the label and length on screen. Runs after the alerts offer closes
    /// too, by either button or a swipe, so the offer never stands between Start and the timer.
    private func begin() {
        starts += 1
        let chosen = label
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
