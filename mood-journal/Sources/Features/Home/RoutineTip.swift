import SwiftUI

/// The one-time tip under the routine: why routines help, and a close button.
struct RoutineTip: View {
    let close: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image(systemName: "list.clipboard.fill")
                .font(.system(size: 30))
                .foregroundStyle(Theme.flame)
                .frame(width: Theme.Size.icon)
                .padding(.top, Theme.Spacing.xxs)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Routines Help You Grow")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text("Get your tailored routine plan to reconnect with yourself daily.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Button(action: close) {
                Image(systemName: "xmark")
                    .font(.system(.footnote, weight: .bold))
                    .foregroundStyle(Theme.secondary)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            }
            .accessibilityLabel("Close tip")
        }
        .card(padding: Theme.Spacing.sm)
        .shadow(color: Theme.plum.opacity(0.12), radius: 18, y: 6)
    }
}
