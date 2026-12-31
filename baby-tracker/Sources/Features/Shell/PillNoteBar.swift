import SwiftData
import SwiftUI

/// "Diaper deleted · Undo" over the tab bar. It comes up from behind the bar and sinks back after a while.
struct PillNoteBar: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver

    var body: some View {
        ZStack {
            if let note = model.note {
                HStack(spacing: Theme.Spacing.md) {
                    Text(note.text)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.background)
                        .lineLimit(2)
                    Spacer(minLength: 0)
                    Button { act(on: note) } label: {
                        Text(note.actionTitle)
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .foregroundStyle(Theme.Tint.feed)
                            .frame(minHeight: Theme.Size.minTap)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                }
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.vertical, Theme.Spacing.xxs)
                .background(Theme.ink, in: .rect(cornerRadius: Theme.Radius.card))
                .environment(\.colorScheme, .light)
                .dynamicTypeSize(...Theme.Typeface.limit)
                .transition(Drawer(beyond: Theme.Size.tabBar * 2))
                .task(id: note.id) {
                    try? await Task.sleep(for: voiceOver ? Motion.noteStaysForVoiceOver : Motion.noteStays)
                    guard !Task.isCancelled else { return }
                    withAnimation(Motion.reduced(Motion.drawer, reduceMotion: reduceMotion)) { model.note = nil }
                }
            }
        }
        .animation(Motion.reduced(Motion.drawer, reduceMotion: reduceMotion), value: model.note?.id)
    }

    private func act(on note: PillNote) {
        model.note = nil
        switch note.action {
        case .restore(let copy):
            LogBook.restore(copy, context: context, model: model)
        case .open(let id):
            let match = FetchDescriptor<LogEntry>(predicate: #Predicate { $0.id == id })
            if let entry = try? context.fetch(match).first { navigator.edit(entry) }
        }
    }
}
