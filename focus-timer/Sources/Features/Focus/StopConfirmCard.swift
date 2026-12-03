import SwiftUI

/// "Are you sure?" before a running batch burns.
struct StopConfirmCard: View {
    let name: String
    let onKeep: () -> Void
    let onStop: () -> Void

    var body: some View {
        CardShell(title: "ARE YOU SURE?") {
            PetView(skin: Catalog.defaultSkin, pose: .sad, size: Theme.Size.pose * 0.6, breathes: false)
            Text("\(name)'S COOKIES WILL BURN.\nTHAT WOULD BE SO SAD.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            VStack(spacing: Theme.Spacing.sm) {
                Button("KEEP BAKING", action: onKeep)
                    .buttonStyle(.ink(.cream))
                Button("STOP BAKING", action: onStop)
                    .buttonStyle(.ink(.coral))
            }
        }
    }
}
