import SwiftUI

/// A wheel of day counts with "Not sure" and "Next", as the reference's period and cycle length
/// questions. "Not sure" keeps the default. An optional banner confirms a purchase just made.
struct NumberWheelStep: View {
    let title: String
    var subtitle: String?
    let range: ClosedRange<Int>
    let unit: String
    let value: Int
    var banner: String?
    /// The chosen value, or nil for "Not sure".
    let onDone: (Int?) -> Void
    @State private var selection = 0

    var body: some View {
        StepScaffold(primaryTitle: "Next", secondaryTitle: "Not sure", onPrimary: { onDone(selection) }, onSecondary: { onDone(nil) }) {
            VStack(spacing: Theme.Spacing.xl) {
                if let banner {
                    Label(banner, systemImage: "checkmark.seal.fill")
                        .font(Theme.Typeface.callout.weight(.medium))
                        .foregroundStyle(Theme.success)
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, Theme.Spacing.sm)
                        .background(Theme.success.opacity(0.12), in: .capsule)
                }
                StepTitle(title: title, subtitle: subtitle)
                Picker(title, selection: $selection) {
                    ForEach(Array(range), id: \.self) { Text("\($0) \(unit)").tag($0) }
                }
                .pickerStyle(.wheel)
                .frame(maxWidth: 240)
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
        .onAppear { selection = min(max(value, range.lowerBound), range.upperBound) }
    }
}
