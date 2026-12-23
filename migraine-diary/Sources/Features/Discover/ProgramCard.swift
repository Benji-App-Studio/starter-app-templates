import SwiftUI

/// A program in the list: its picture, badge, title and how far along you are.
struct ProgramCard: View {
    let program: Program
    @Environment(AppModel.self) private var model

    private var done: Int { program.lessons.filter { model.doneLessons.contains($0.id) }.count }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(program.image)
                .resizable()
                .scaledToFill()
                .frame(height: Theme.Size.cover)
                .frame(maxWidth: .infinity)
                .clipped()
                .overlay(alignment: .topLeading) {
                    StatusPill(text: program.badge.rawValue, color: program.needsPlus ? Theme.warm : Theme.accent)
                        .background(Theme.surface.opacity(Theme.overlayOpacity), in: .capsule)
                        .padding(Theme.Spacing.sm)
                }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(program.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(program.summary)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: Theme.Spacing.xs) {
                    Label("\(program.lessons.count) lessons", systemImage: "book")
                    if done > 0 {
                        Text("·")
                        Text(done == program.lessons.count ? "Finished" : "\(done) read")
                            .foregroundStyle(Theme.accent)
                    }
                    if program.needsPlus && !model.entitled {
                        Spacer()
                        Image(systemName: "lock.fill")
                            .accessibilityLabel("Plus")
                    }
                }
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
            }
            .padding(Theme.Spacing.md)
        }
        .multilineTextAlignment(.leading)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }
}
