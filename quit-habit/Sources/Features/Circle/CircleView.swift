import SwiftData
import SwiftUI

/// The Circle tab: a private space for your own posts about the journey, the house rules, and
/// a way to write to an expert. No accounts, no strangers: posts stay on this iPhone.
struct CircleView: View {
    @Environment(Celebrations.self) private var celebrations
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Query(sort: \CirclePost.date, order: .reverse) private var posts: [CirclePost]
    @State private var composing = false
    @State private var published = false
    @State private var filter: CircleCategory?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    Masthead(title: "Circle", subtitle: "Your space to share how it's going.")
                    CircleRulesCard()
                    PrimaryButton(title: "Create a post", systemImage: "square.and.pencil") { composing = true }
                    ScrollView(.horizontal) {
                        HStack(spacing: Theme.Spacing.xs) {
                            ChoiceChip(title: "All categories", isSelected: filter == nil) { filter = nil }
                            ForEach(CircleCategory.allCases) { category in
                                ChoiceChip(title: category.title, isSelected: filter == category) {
                                    filter = filter == category ? nil : category
                                }
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                    .sensoryFeedback(.selection, trigger: filter)
                    if shown.isEmpty {
                        ContentUnavailableView("No posts yet", systemImage: "bubble.left.and.bubble.right",
                                               description: Text(filter == nil ? "Your first post could be how today went." : "Nothing in this category yet."))
                    } else {
                        VStack(spacing: Theme.Spacing.sm) {
                            ForEach(shown) { post in
                                CirclePostCard(post: post, onLike: { like(post) }, onDelete: { delete(post) })
                            }
                        }
                    }
                    ExpertCard { openURL(expertMail) }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Theme.background)
            .statusBarScrim()
            .toolbar(.hidden, for: .navigationBar)
            .sensoryFeedback(.success, trigger: posts.count) { old, new in new > old }
            .sheet(isPresented: $composing, onDismiss: celebrateIfPublished) {
                CreatePostSheet(onPublished: markPublished)
            }
        }
    }

    private var shown: [CirclePost] {
        posts.filter { filter == nil || $0.categoryValue == filter }
    }

    private var service: LocalCommunityService { LocalCommunityService(context: context) }

    private var expertMail: URL {
        URL(string: "mailto:\(AppConfig.supportEmail)?subject=Question%20for%20an%20expert") ?? AppConfig.privacyURL
    }

    private func like(_ post: CirclePost) {
        try? service.toggleLike(post)
    }

    private func delete(_ post: CirclePost) {
        try? service.delete(post)
    }

    private func markPublished() {
        published = true
    }

    /// The trophy is shown once the compose sheet is gone, so the two never overlap.
    private func celebrateIfPublished() {
        guard published else { return }
        published = false
        TrophyAwarder.award(.shareExperience, in: context, celebrations: celebrations)
    }
}
