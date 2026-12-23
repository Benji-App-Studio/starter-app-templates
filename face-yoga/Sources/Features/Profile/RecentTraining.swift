import SwiftUI

/// The last few routines as small cards. A card opens the routine again.
struct RecentTraining: View {
    let sessions: [WorkoutSession]
    let onOpen: (Workout) -> Void

    private func dayLabel(_ date: Date) -> String {
        if Calendar.current.isDateInToday(date) { return "Today" }
        if Calendar.current.isDateInYesterday(date) { return "Yesterday" }
        return date.formatted(.dateTime.day().month(.abbreviated))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Recent Training").font(Theme.Typeface.title3).foregroundStyle(Theme.ink)
            if sessions.isEmpty {
                Text("Your finished routines will appear here.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.optionHeight, alignment: .leading)
            } else {
                ScrollView(.horizontal) {
                    HStack(spacing: Theme.Spacing.sm) {
                        ForEach(sessions) { session in
                            let workout = CatalogConfig.workout(id: session.workoutID)
                            Button { if let workout { onOpen(workout) } } label: {
                                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                    Text(session.title)
                                        .font(Theme.Typeface.headline)
                                        .foregroundStyle(Theme.ink)
                                        .multilineTextAlignment(.leading)
                                        .lineLimit(2, reservesSpace: true)
                                    Spacer(minLength: 0)
                                    HStack(alignment: .bottom) {
                                        Text(dayLabel(session.date))
                                            .font(Theme.Typeface.caption)
                                            .foregroundStyle(Theme.muted)
                                        Spacer(minLength: 0)
                                        ArtImage(name: workout?.art ?? Art.miraFront).frame(width: 52, height: 52)
                                    }
                                }
                                .padding(Theme.Spacing.sm)
                                .frame(width: 150, height: 120, alignment: .topLeading)
                                .background((workout?.tint ?? .peach).color, in: .rect(cornerRadius: Theme.Radius.row))
                                .contentShape(.rect(cornerRadius: Theme.Radius.row))
                            }
                            .buttonStyle(PressStyle())
                            .disabled(workout == nil)
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                .scrollIndicators(.hidden)
                .scrollClipDisabled()
                .dynamicTypeSize(...Theme.illustrationTypeLimit)
            }
        }
        .card()
    }
}
