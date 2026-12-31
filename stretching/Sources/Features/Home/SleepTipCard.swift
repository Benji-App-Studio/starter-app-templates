import SwiftUI

/// For people who said they sleep under seven hours: a pointer to Better Sleep.
struct SleepTipCard: View {
    let program: StretchProgram

    var body: some View {
        NavigationLink(value: ProgramRoute(programID: program.id)) {
            HStack(spacing: Theme.Spacing.md) {
                Image(systemName: "moon.stars.fill")
                    .font(.title2)
                    .foregroundStyle(Theme.accent)
                    .frame(width: Theme.Size.iconWell)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Sleep a little better")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text("You said you sleep under seven hours. \(program.title) is \(program.dayCount) slow evening classes.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .card()
        }
        .buttonStyle(PressStyle())
    }
}
