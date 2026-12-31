import SwiftUI

/// What the search found, best match first, in one card. With nothing typed yet it offers a few words to start.
struct SearchResults: View {
    let query: String
    let progress: TrainingProgress
    let isEntitled: Bool
    let onPick: (String) -> Void

    private static let ideas = ["Come when called", "Barking", "Biting", "Pulling", "Potty", "Bath"]

    var body: some View {
        let hits = LibrarySearch.hits(for: query)
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            if query.trimmingCharacters(in: .whitespaces).isEmpty {
                Text("Try one of these")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                FlowLayout(spacing: Theme.Spacing.xs) {
                    ForEach(Self.ideas, id: \.self) { idea in
                        Chip(title: idea, isSelected: false, look: .filter) { onPick(idea) }
                    }
                }
            } else if hits.isEmpty {
                EmptyState(pose: .leaveIt, title: "Biscuit found nothing", message: "Try another word, like \"barking\" or \"sit\".")
                    .card()
            } else {
                VStack(spacing: 0) {
                    ForEach(hits) { hit in
                        if hit != hits.first { Divider().overlay(Theme.hairline).padding(.leading, Theme.Size.thumb + Theme.Spacing.sm) }
                        row(hit)
                    }
                }
                .padding(.horizontal, Theme.Spacing.sm)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(Motion.unfold, value: hits)
    }

    @ViewBuilder
    private func row(_ hit: LibrarySearch.Hit) -> some View {
        switch hit {
        case .course(let course):
            link(.course(course.id), pose: course.pose, tint: .of(course), title: course.title,
                 note: "\(course.kind.title) · \(CourseProgress(course: course, done: progress.lessonsDone(in: course)).title)",
                 isLocked: !course.isFree && !isEntitled)
        case .command(let command):
            link(.command(command.id), pose: command.pose, tint: .of(command), title: command.title,
                 note: "Command · \(progress.commands.contains(command.id) ? "Mastered" : command.levelTitle)", isLocked: !isEntitled)
        case .article(let article):
            link(.article(article.id), pose: article.pose, tint: .of(article), title: article.title,
                 note: "\(article.kind.title) · \(article.minutes) min read", isLocked: !isEntitled)
        }
    }

    private func link(_ route: Route, pose: MascotPose, tint: TileTint, title: String, note: String, isLocked: Bool) -> some View {
        NavigationLink(value: route) {
            HStack(spacing: Theme.Spacing.sm) {
                ArtTile(pose: pose, tint: tint, size: Theme.Size.searchArt)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                    Text(note).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                if isLocked { ProCrown() }
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, Theme.Spacing.sm)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityValue(isLocked ? "Included with a subscription" : "")
    }
}
