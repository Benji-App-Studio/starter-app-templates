import SwiftData
import SwiftUI

/// The one screen: the week of moons with the streak, the ring, two facts, the plan chips and the
/// action that fits the moment. The ring and the digits tick from the stored start date through
/// `TimelineView`.
struct TimerView: View {
    @Environment(FastingPreferences.self) private var preferences
    @Query(sort: \Fast.startedAt, order: .reverse) private var fasts: [Fast]
    @State private var editor: EditorTarget?

    private var active: Fast? { fasts.first { $0.isRunning } }
    private var plan: FastingProtocol { active.map { FastingProtocol.with(id: $0.protocolID) } ?? preferences.plan }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            WeekMoons(fasts: fasts, active: active)
                .padding(.horizontal, Theme.Spacing.gutter)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)

            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                TimerRing(active: active, plan: plan, now: timeline.date)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, Theme.Spacing.gutter)

            TimelineView(.everyMinute) { timeline in
                TimerFacts(active: active, plan: plan, now: timeline.date)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)

            ProtocolPicker(selection: plan.id, onSelect: changePlan)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)

            TimerFooter(active: active, plan: plan, onEditStart: editStart)
                .padding(.horizontal, Theme.Spacing.gutter)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
        .padding(.top, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.xs)
        .background {
            TimelineView(.everyMinute) { timeline in
                NightSky(dawn: active?.progress(at: timeline.date) ?? 0)
            }
        }
        .sheet(item: $editor) { target in
            FastEditorView(target: target, preferences: preferences)
        }
    }

    private func changePlan(_ plan: FastingProtocol) {
        Task { await FastActions.changePlan(to: plan, active: active, preferences: preferences) }
    }

    private func editStart() {
        guard let active else { return }
        editor = .edit(active)
    }
}
