import SwiftUI

/// The card over the top of a page: a how-to step, a daily prompt or a workbook exercise.
/// Folds down to a small pill so it never blocks drawing for long.
struct PageNoteCard: View {
    let symbol: String
    let eyebrow: String
    let title: String
    var message: String?
    @Binding var isFolded: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if isFolded {
                Button {
                    withAnimation(reduceMotion ? nil : Motion.step) { isFolded = false }
                } label: {
                    Label(eyebrow, systemImage: symbol)
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.onAccent)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .frame(minHeight: 34)
                        .background(Theme.accent, in: .capsule)
                        .frame(minHeight: Theme.Size.tap)
                }
                .buttonStyle(PressStyle())
                .accessibilityHint("Shows the card")
                .transition(.opacity)
            } else {
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    Image(systemName: symbol)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                        .frame(width: 28)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(eyebrow.uppercased())
                            .font(Theme.Typeface.small.weight(.semibold))
                            .foregroundStyle(Theme.studioSecondary)
                        Text(title)
                            .font(Theme.Typeface.title3)
                            .foregroundStyle(Theme.studioInk)
                            .fixedSize(horizontal: false, vertical: true)
                        if let message {
                            Text(message)
                                .font(Theme.Typeface.subheadline)
                                .foregroundStyle(Theme.studioSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Spacer(minLength: 0)
                    Button {
                        withAnimation(reduceMotion ? nil : Motion.step) { isFolded = true }
                    } label: {
                        Image(systemName: "chevron.up")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Theme.studioInk)
                            .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    }
                    .accessibilityLabel("Fold the card")
                }
                .padding(.leading, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.studioRaised.opacity(0.96), in: .rect(cornerRadius: Theme.Radius.card))
                .shadow(color: .black.opacity(0.3), radius: 14, y: 6)
                .transition(reduceMotion ? .opacity : .opacity.combined(with: .offset(y: -10)))
                .accessibilityElement(children: .contain)
            }
        }
    }
}
