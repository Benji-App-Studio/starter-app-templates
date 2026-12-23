import SwiftUI

/// The reminders card at the top of Settings: a big title, On or Off, the schedule in two quiet
/// lines, and Pip peeking from behind an alarm clock that runs off the card's right edge.
struct RemindersCard: View {
    let isOn: Bool
    let window: String
    let interval: String

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            let titleRow = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
                : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
            titleRow {
                Text("Reminders")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.accentInk)
                if !typeSize.isAccessibilitySize { Spacer(minLength: Theme.Spacing.xs) }
                HStack(spacing: Theme.Spacing.xxs) {
                    Text(isOn ? "On" : "Off")
                    Chevron(color: isOn ? Theme.accentInk : Theme.secondary)
                }
                .font(Theme.Typeface.headline)
                .foregroundStyle(isOn ? Theme.accentInk : Theme.secondary)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(isOn ? "Every \(interval)" : "No nudges for now")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.secondary)
                if isOn {
                    Text(window)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .padding(.trailing, typeSize.isAccessibilitySize ? 0 : Theme.Size.settingsArt * 0.7)
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.settingsCard, alignment: .topLeading)
        .background(alignment: .bottomTrailing) {
            if !typeSize.isAccessibilitySize {
                Image(decorative: "reminders-clock")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: Theme.Size.settingsArt, maxHeight: Theme.Size.settingsArtHeight)
                    .offset(x: Theme.Spacing.md, y: Theme.Spacing.sm)
                    .accessibilityHidden(true)
            }
        }
        .background(Theme.accentWash)
        .clipShape(.rect(cornerRadius: Theme.Radius.settingsCard))
        .contentShape(.rect(cornerRadius: Theme.Radius.settingsCard))
        .accessibilityElement(children: .combine)
    }
}
