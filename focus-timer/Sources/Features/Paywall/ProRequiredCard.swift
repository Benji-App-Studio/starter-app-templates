import SwiftUI

/// A locked Pro setting: what it does and the way to unlock it.
struct ProRequiredCard: View {
    let onPro: () -> Void
    let onClose: () -> Void

    var body: some View {
        CardShell(title: "PRO NEEDED") {
            HStack(spacing: Theme.Spacing.md) {
                lock
                Image(decorative: "icon-pie")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 56, height: 56)
                lock
            }
            .accessibilityHidden(true)
            Text("STRICT FOCUS COMES WITH \(PaywallConfig.title).")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text("LEAVE THE APP DURING A SESSION AND THE BATCH BURNS. LOCKING YOUR SCREEN IS FINE.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
            Button("GET PRO", action: onPro)
                .buttonStyle(.compact(.cream))
            Button("CLOSE", action: onClose)
                .buttonStyle(.compact(.coral, height: Theme.Size.smallButton))
        }
    }

    private var lock: some View {
        Image(systemName: "lock.fill")
            .font(.system(size: 26, weight: .bold))
            .foregroundStyle(Theme.coral)
    }
}
