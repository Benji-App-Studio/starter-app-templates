import SwiftUI

/// The month-long challenge across the top of Home and Programs.
struct ChallengeCard: View {
    let program: StretchProgram
    let done: Int
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        NavigationLink(value: program) {
            HStack(alignment: .center, spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("CHALLENGE")
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(Theme.onAccent.opacity(0.85))
                    Text(program.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.onAccent)
                        .multilineTextAlignment(.leading)
                    Text(done == 0 ? "A class a day for \(program.dayCount) days" : "Day \(min(done + 1, program.dayCount)) of \(program.dayCount)")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.onAccent.opacity(0.9))
                    ProgressBar(value: Double(done) / Double(program.dayCount), tint: Theme.onAccent)
                        .padding(.top, Theme.Spacing.xxs)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if !typeSize.isAccessibilitySize {
                    Image(program.art)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 110)
                        .accessibilityHidden(true)
                }
            }
            .padding(Theme.Spacing.lg)
            .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.card))
            // The challenge is part of Pro: say so before the tap, like the other locked cards.
            .overlay(alignment: .topTrailing) { LockBadge(isLocked: !model.isUnlocked(program)) }
        }
        .buttonStyle(PressStyle())
    }
}
