import SwiftUI

/// The yellow pill that opens today's check-in.
struct CheckInPrompt: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Art.weatherSunny.image
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.goalIcon, height: Theme.Size.goalIcon)
                Text("How are you today?")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.onSun)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.onSun)
            }
            .padding(Theme.Spacing.md)
            .background(Theme.sun, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
    }
}
