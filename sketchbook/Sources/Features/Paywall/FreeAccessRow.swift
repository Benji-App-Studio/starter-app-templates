import SwiftUI

/// The trial switch. On: the plans start with free days. Off: they are bought straight away.
struct FreeAccessRow: View {
    @Binding var isOn: Bool
    let trialDays: Int?

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(isOn ? "Free access enabled!" : "Not sure yet? Enable free access")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.opacity)
                if isOn, let trialDays {
                    Text("Try everything for \(trialDays) days before you pay")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
        }
        .tint(Theme.accent)
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay { RoundedRectangle(cornerRadius: Theme.Radius.control).strokeBorder(Theme.hairline) }
    }
}
