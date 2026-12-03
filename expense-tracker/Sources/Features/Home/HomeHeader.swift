import SwiftUI

/// The top row of Home: the period navigator centred and Settings on the right.
struct HomeHeader: View {
    let period: Period
    let isCurrent: Bool
    let step: (Int) -> Void
    let reset: () -> Void
    let openSettings: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Color.clear.frame(width: Theme.Size.hit, height: Theme.Size.hit)
            Spacer(minLength: 0)
            PeriodNavigator(title: period.title, isCurrent: isCurrent, step: step, reset: reset)
            Spacer(minLength: 0)
            Button("Settings", systemImage: "gearshape", action: openSettings)
                .labelStyle(.iconOnly)
                .font(.system(size: 19, weight: .regular))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .buttonStyle(PressStyle())
        }
        .padding(.horizontal, Theme.Spacing.xs)
    }
}
