import SwiftUI

/// Shown on Home until you join a program: the one Noa picked from your answers.
struct RecommendedProgramCard: View {
    let program: StretchProgram

    var body: some View {
        NavigationLink(value: program) {
            HStack(spacing: Theme.Spacing.md) {
                Image(program.art)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 88, height: 88)
                    .background(Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.control))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Recommended program")
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(Theme.accent)
                    Text(program.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text("\(program.dayCount) days · about \(program.averageMinutes) min a day")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Theme.muted)
            }
            .card()
        }
        .buttonStyle(PressStyle())
    }
}
