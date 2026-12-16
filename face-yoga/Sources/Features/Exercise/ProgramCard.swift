import SwiftUI

/// One day of the programme, as in the reference: Mira's pose fills the card on its wash, and the
/// day, the routine's name, its areas and Start sit on a soft fade at the bottom.
struct ProgramCard: View {
    let workout: Workout
    let day: Int
    let total: Int
    let isDone: Bool
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                Spacer(minLength: Theme.Size.programArt * 0.78)
                details
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.programCard, alignment: .bottom)
            .background(alignment: .top) {
                ZStack(alignment: .top) {
                    workout.tint.color
                    ArtImage(name: workout.art)
                        .frame(height: Theme.Size.programArt)
                        .padding(.top, Theme.Spacing.md)
                }
            }
            .overlay(alignment: .topTrailing) {
                // Kept small at large text sizes so it never covers Mira's face.
                status.padding(Theme.Spacing.sm).dynamicTypeSize(...Theme.denseTypeLimit)
            }
            .clipShape(.rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(isLocked ? "Opens the plans" : "Opens the routine")
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("\(Text("Day \(day)").fontWeight(.semibold).foregroundStyle(Theme.ink)) of \(total)")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
            Text(workout.title)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            WrapLayout(spacing: Theme.Spacing.xxs) {
                ForEach(workout.areas) { area in
                    Pill(text: area.title, fill: Theme.well, ink: Theme.muted)
                }
            }
            Label(isLocked ? "Unlock" : (isDone ? "Practise again" : "Start"), systemImage: isLocked ? "lock.fill" : "play.fill")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.onAccent)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(maxWidth: .infinity)
                .frame(minHeight: Theme.Size.cardButton)
                .background(Theme.accent, in: .capsule)
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .padding(.top, Theme.Spacing.xs)
        }
        .padding(Theme.Spacing.md)
        .padding(.top, Theme.Spacing.xl)
        .background {
            // The fade lets the pose show through above the words and keeps them readable.
            LinearGradient(stops: [
                .init(color: Theme.surface.opacity(0), location: 0),
                .init(color: Theme.surface.opacity(0.94), location: 0.28),
                .init(color: Theme.surface, location: 0.5),
            ], startPoint: .top, endPoint: .bottom)
        }
    }

    @ViewBuilder private var status: some View {
        if isLocked {
            ProBadge()
        } else if isDone {
            Label("Done", systemImage: "checkmark.circle.fill")
                .font(Theme.Typeface.badge)
                .foregroundStyle(Theme.sage)
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.vertical, Theme.Spacing.xxs)
                .background(Theme.sageSoft, in: .capsule)
        }
    }
}
