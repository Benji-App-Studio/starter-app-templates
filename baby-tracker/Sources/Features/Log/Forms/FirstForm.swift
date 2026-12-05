import SwiftUI

/// A baby first: the date and what happened, like "First word: mama".
struct FirstForm: View {
    @Bindable var draft: LogDraft
    @FocusState private var focused: Bool

    private let ideas = ["First smile", "First laugh", "Rolled over", "First tooth", "First word", "First steps", "First solid food", "Slept through the night"]

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            FormGroup {
                DateRow(label: "Date", date: $draft.start, components: .date)
                FormRow(label: "Baby First") {
                    TextField("First word: mama", text: $draft.title)
                        .multilineTextAlignment(.trailing)
                        .focused($focused)
                        .foregroundStyle(Theme.ink)
                }
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Ideas")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.secondary)
                FlowLayout {
                    ForEach(ideas, id: \.self) { idea in
                        Chip(title: idea, isOn: draft.title == idea) { draft.title = idea }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
