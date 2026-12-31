import SwiftUI

/// A first time: the date and what happened, like "First word: mama". Ideas help while it is empty.
struct FirstForm: View {
    @Bindable var draft: LogDraft

    private let ideas = ["First smile", "First laugh", "Rolled over", "First tooth", "First word", "First steps", "First solid food", "Slept through the night"]

    var body: some View {
        FormGroup {
            LogDateRow(label: "Date", date: $draft.start, components: .date)
            FormField(label: "What happened", placeholder: "First word: mama", text: $draft.title)
            if draft.title.isEmpty {
                FlowLayout {
                    ForEach(ideas, id: \.self) { idea in
                        Chip(title: idea, isOn: false) { draft.title = idea }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.vertical, Theme.Spacing.md)
                .transition(Unfold())
            }
        }
        .animation(Motion.card, value: draft.title.isEmpty)
    }
}
