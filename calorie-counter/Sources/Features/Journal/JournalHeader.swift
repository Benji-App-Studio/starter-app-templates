import SwiftUI

/// The row at the top of the Journal's white sheet: "<", a pill with the day, ">". It stays pinned
/// while the day scrolls under it.
struct JournalHeader: View {
    @Binding var day: Int

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            arrow("Previous day", "chevron.left") { day = DayKey.shift(day, by: -1) }
            Label {
                Text(DayKey.title(for: day))
                    .contentTransition(.numericText())
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            } icon: {
                Image(systemName: "calendar")
            }
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: 36)
            .background(Theme.card, in: .capsule)
            arrow("Next day", "chevron.right") { day = DayKey.shift(day, by: 1) }
                .disabled(day >= DayKey.today)
                .opacity(day >= DayKey.today ? 0.3 : 1)
        }
        .frame(maxWidth: .infinity)
        .animation(Motion.quick, value: day)
    }

    private func arrow(_ title: String, _ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.footnote.weight(.bold))
                .foregroundStyle(Theme.ink)
                .frame(width: 36, height: 36)
                .background(Theme.card, in: .circle)
                .frame(width: Theme.Size.target, height: Theme.Size.target)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(title)
    }
}
