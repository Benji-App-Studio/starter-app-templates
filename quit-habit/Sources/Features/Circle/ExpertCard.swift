import SwiftUI

/// "Ask an expert" opens Mail to the support address set in App.xcconfig.
struct ExpertCard: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                Image(systemName: "stethoscope")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Theme.mint)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Ask an expert").font(Theme.Typeface.labelStrong).foregroundStyle(Theme.ink)
                    Text("Write to us and we'll point you to the right help.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "envelope").foregroundStyle(Theme.secondary)
            }
            .card()
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
