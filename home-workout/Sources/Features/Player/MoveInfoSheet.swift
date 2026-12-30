import SwiftUI

/// How to do a move: the partner doing it, the name, the form tip, and any swap.
struct MoveInfoSheet: View {
    let move: Move
    let partner: Partner
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                MotionDisc(partner: partner, pose: move.exercise.rawValue)
                    .artHeight(240)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text(move.exercise.title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Label {
                        Text(move.exercise.tip).foregroundStyle(Theme.ink)
                    } icon: {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.done)
                    }
                    .font(Theme.Typeface.body)
                    if let reason = move.swapReason {
                        Label {
                            Text("Instead of \(move.original.title.lowercased()), for \(reason.reason)").foregroundStyle(Theme.ink)
                        } icon: {
                            Image(systemName: "arrow.triangle.swap").foregroundStyle(Theme.accent)
                        }
                        .font(Theme.Typeface.body)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .overlay(alignment: .topTrailing) {
            CloseButton { dismiss() }
                .padding(Theme.Spacing.sm)
        }
        .background(Theme.background)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}
