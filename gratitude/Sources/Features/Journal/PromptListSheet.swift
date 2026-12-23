import SwiftUI

/// "Show All": every prompt that suits the person's focuses. Tapping one puts it on the page.
struct PromptListSheet: View {
    let current: String
    let pick: (String) -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(PromptPicker.pool(for: model.focuses), id: \.text) { prompt in
                Button {
                    pick(prompt.text)
                    dismiss()
                } label: {
                    HStack(spacing: Theme.Spacing.sm) {
                        Text(prompt.text)
                            .font(Theme.Typeface.page)
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        if prompt.text == current {
                            Image(systemName: "checkmark")
                                .foregroundStyle(Theme.accent)
                                .accessibilityLabel("Current prompt")
                        }
                    }
                    .frame(minHeight: Theme.Size.tapTarget)
                }
            }
            .navigationTitle("All prompts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
        }
    }
}
