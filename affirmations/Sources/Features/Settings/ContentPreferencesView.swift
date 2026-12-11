import SwiftUI

/// The topics that shape the General feed. The same eight as the onboarding question.
struct ContentPreferencesView: View {
    @Environment(AppModel.self) private var model

    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: 2)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Select all the topics that interest you. General draws more from these.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                    ForEach(LibraryCategory.topics) { topic in
                        ChoiceTile(title: topic.title, isSelected: model.profile.topics.contains(topic.id)) {
                            toggle(topic.id)
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(Theme.background)
        .navigationTitle("Content preferences")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: model.profile.topics)
    }

    private func toggle(_ id: String) {
        if let index = model.profile.topics.firstIndex(of: id) {
            model.profile.topics.remove(at: index)
        } else {
            model.profile.topics.append(id)
        }
    }
}
