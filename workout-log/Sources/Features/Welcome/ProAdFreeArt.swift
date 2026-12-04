import SwiftUI

/// Pro tour page one: a phone with a workout list and an ad block crossed out.
struct ProAdFreeArt: View {
    var body: some View {
        ProPhoneFrame {
            ForEach(0..<2, id: \.self) { _ in
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: "dumbbell.fill")
                        .font(Theme.Icon.row)
                        .foregroundStyle(Theme.accent)
                        .frame(width: Theme.Size.iconCell)
                    Capsule().fill(Theme.raised).frame(height: Theme.Size.progressBar)
                }
                .padding(Theme.Spacing.sm)
                .background(Theme.background, in: .rect(cornerRadius: Theme.Radius.table))
            }
            ZStack {
                RoundedRectangle(cornerRadius: Theme.Radius.table)
                    .fill(Theme.raised)
                Text(verbatim: "AD")
                    .font(Theme.Typeface.numeralMedium)
                    .foregroundStyle(Theme.muted)
                Image(systemName: "nosign")
                    .font(Theme.Typeface.splash)
                    .foregroundStyle(Theme.record)
            }
            .frame(height: Theme.Size.chip * 2)
        }
        .accessibilityHidden(true)
    }
}
