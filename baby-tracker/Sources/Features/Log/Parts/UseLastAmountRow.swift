import SwiftUI

/// "Same as last time: 90 mL": one tap fills in the amount of the last entry.
struct UseLastAmountRow: View {
    let millilitres: Double
    let use: () -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        Button(action: use) {
            Text("Same as last time: \(model.units.volume.format(millilitres))")
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(Theme.accent)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.minTap)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .transition(Unfold())
    }
}
