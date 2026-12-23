import SwiftUI

/// A program in the list: art, title, length and your progress.
struct ProgramCard: View {
    let program: StretchProgram
    let done: Int
    let isActive: Bool
    let isLocked: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Art beside the text, or above it at the accessibility text sizes so words never break.
    private var layout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
    }

    var body: some View {
        layout {
            Image(program.art)
                .resizable()
                .scaledToFit()
                .padding(Theme.Spacing.xxs)
                .frame(width: 92, height: 92)
                .background(Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.control))
                .overlay(alignment: .topTrailing) { LockBadge(isLocked: isLocked, compact: true) }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                if isActive {
                    Text("MY PROGRAM")
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(Theme.accent)
                }
                Text(program.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text("\(program.dayCount) days · about \(program.averageMinutes) min a day")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                if done > 0 {
                    ProgressBar(value: Double(done) / Double(program.dayCount))
                        .padding(.top, Theme.Spacing.xxs)
                    Text("\(done) of \(program.dayCount) days")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            if !typeSize.isAccessibilitySize {
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Theme.muted)
            }
        }
        .card(padding: Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
