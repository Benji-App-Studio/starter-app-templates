import SwiftUI

struct StreakButton: View {
    let streak: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xxs) {
                Image("art-flame")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 22)
                    .saturation(streak > 0 ? 1 : 0)
                    .opacity(streak > 0 ? 1 : 0.6)
                Text("\(streak)")
                    .font(Theme.Typeface.headline)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
            }
            .frame(minWidth: Theme.Size.tap, minHeight: Theme.Size.tap)
        }
        .accessibilityLabel("Streak: \(streak == 1 ? "1 day" : "\(streak) days"). Open activity")
    }
}
