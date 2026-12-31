import SwiftUI

/// "Rest between sets 1m 30s": one row above the exercises, because the length counts for all of them.
struct RestLengthRow: View {
    let seconds: Int
    let onChange: (Int) -> Void

    var body: some View {
        Menu {
            Section("Rest after each set") {
                ForEach(TrainingOptions.restSeconds, id: \.self) { option in
                    if option == seconds {
                        Button(Formats.rest(option), systemImage: "checkmark") { onChange(option) }
                    } else {
                        Button(Formats.rest(option)) { onChange(option) }
                    }
                }
            }
        } label: {
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: "timer")
                    .font(Theme.Icon.row)
                    .foregroundStyle(Theme.accent)
                    .accessibilityHidden(true)
                Text("Rest between sets")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.xs)
                Text(Formats.rest(seconds))
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.muted)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                Image(systemName: "chevron.up.chevron.down")
                    .font(Theme.Icon.chevron)
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.row)
            .cardBackground()
            .contentShape(.rect)
        }
        .accessibilityLabel("Rest between sets, \(Formats.rest(seconds))")
        .accessibilityHint("Changes how long you rest after each set")
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
