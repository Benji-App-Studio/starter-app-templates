import SwiftUI

/// Build your own mix: tick the topics, save, and the feed draws from all of them. Premium.
struct MixBuilderView: View {
    /// Called after saving, so the topics sheet behind can close too.
    let onSaved: () -> Void
    @Environment(FeedSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    @State private var chosen: Set<String> = []

    var body: some View {
        NavigationStack {
            List {
                ForEach(LibrarySection.allCases) { section in
                    Section(section.title) {
                        ForEach(LibraryCategory.inSection(section)) { topic in
                            Button {
                                if chosen.contains(topic.id) { chosen.remove(topic.id) } else { chosen.insert(topic.id) }
                            } label: {
                                HStack(spacing: Theme.Spacing.sm) {
                                    Image(topic.tileImage)
                                        .resizable()
                                        .frame(width: 34, height: 34)
                                        .clipShape(.rect(cornerRadius: 8))
                                    Text(topic.title)
                                        .font(Theme.Typeface.body)
                                        .foregroundStyle(Theme.ink)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    SelectionMark(isSelected: chosen.contains(topic.id))
                                }
                                .contentShape(.rect)
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(chosen.contains(topic.id) ? .isSelected : [])
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Your mix")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: chosen.isEmpty ? "Pick at least one topic" : "Save mix (\(chosen.count))", isEnabled: !chosen.isEmpty, action: save)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(Theme.background)
            }
        }
        .tint(Theme.ink)
        .onAppear { chosen = Set(settings.state.mix) }
        .sensoryFeedback(.selection, trigger: chosen)
    }

    private func save() {
        // Keep the library's order so the tile and the feed are the same every time.
        settings.state.mix = LibraryCategory.all.map(\.id).filter(chosen.contains)
        settings.state.selection = FeedSelection.mix
        dismiss()
        onSaved()
    }
}
