import SwiftUI

/// "Feelings": a card per word with a red minus (asks first), a drag handle to reorder, and
/// "Add new feeling" on top, which pushes "Create new feeling".
struct FeelingsEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(FeelingStore.self) private var store
    @State private var adds = false
    @State private var pending: (word: String, group: FeelingStore.Group)?

    var body: some View {
        List {
            Button { adds = true } label: {
                Label("Add new feeling", systemImage: "plus")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget, alignment: .leading)
            }
            .listRowBackground(rowBackground)
            ForEach(FeelingStore.Group.allCases) { group in
                Section {
                    ForEach(store.words(group), id: \.self) { word in
                        HStack(spacing: Theme.Spacing.sm) {
                            Button { pending = (word, group) } label: {
                                Image(systemName: "minus.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(.white, Theme.danger)
                                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Remove \(word)")
                            Text(word)
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.ink)
                        }
                        .listRowBackground(rowBackground)
                        .deleteDisabled(true)
                    }
                    .onMove { store.move($0, to: $1, in: group) }
                } header: {
                    Text(group.title)
                        .font(Theme.Typeface.captionBold)
                        .foregroundStyle(Theme.secondary)
                }
            }
        }
        .listStyle(.plain)
        .listRowSpacing(Theme.Spacing.xs)
        .listRowSeparator(.hidden)
        .scrollContentBackground(.hidden)
        .contentMargins(.horizontal, Theme.Spacing.gutter, for: .scrollContent)
        .environment(\.editMode, .constant(.active))
        .paperBackground()
        .navigationTitle("Feelings")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Back", systemImage: "chevron.left") { dismiss() }
            }
        }
        .navigationDestination(isPresented: $adds) { NewFeelingView() }
        .centeredDialog(item: $pending, title: "Remove this feeling?",
                        message: { "“\($0.word)” leaves this list. Cards you already saved keep it." },
                        actions: { pending in
                            [DialogAction(title: "Cancel", role: .cancel),
                             DialogAction(title: "Remove", role: .destructive) { store.remove(pending.word, from: pending.group) }]
                        })
    }

    private var rowBackground: some View {
        RoundedRectangle(cornerRadius: Theme.Radius.small).fill(Theme.card)
    }
}
