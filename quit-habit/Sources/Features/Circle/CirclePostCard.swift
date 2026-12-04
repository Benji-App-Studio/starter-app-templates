import SwiftUI

struct CirclePostCard: View {
    let post: CirclePost
    let onLike: () -> Void
    let onDelete: () -> Void
    @State private var confirmsDelete = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Text(post.categoryValue.title)
                    .font(Theme.Typeface.small)
                    .foregroundStyle(Theme.accentInk)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(Theme.accentWash, in: .capsule)
                Spacer()
                Text(post.date, format: .relative(presentation: .named))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Text(post.title).font(Theme.Typeface.heading).foregroundStyle(Theme.ink)
            Text(post.body).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
            HStack {
                Button(action: onLike) {
                    Label(post.liked ? "Liked" : "Like", systemImage: post.liked ? "heart.fill" : "heart")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(post.liked ? Theme.coral : Theme.secondary)
                        .frame(minHeight: Theme.Size.tapTarget)
                }
                .buttonStyle(PressStyle())
                .sensoryFeedback(.selection, trigger: post.liked)
                Spacer()
                IconButton(title: "Delete post", systemImage: "trash") { confirmsDelete = true }
            }
        }
        .card()
        .confirmationDialog("Delete this post?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive, action: onDelete)
        }
    }
}
