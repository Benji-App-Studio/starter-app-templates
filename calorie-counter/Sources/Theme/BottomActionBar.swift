import SwiftUI

/// Back circle on the left, the primary button filling the rest. Either can be absent: single-select
/// steps show only the back circle, interstitials without history only the button.
struct BottomActionBar: View {
    var title: String?
    var isEnabled = true
    var onBack: (() -> Void)?
    var onPrimary: (() -> Void)?
    /// While a field is being typed in, the button becomes a full-width bar sitting on the keyboard.
    var docked = false

    var body: some View {
        if docked, let title, let onPrimary {
            Button(action: onPrimary) {
                Text(title)
                    .font(Theme.Typeface.button)
                    .foregroundStyle(Theme.onButton)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.button)
                    .background(Theme.button.opacity(isEnabled ? 1 : 0.35))
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .disabled(!isEnabled)
        } else {
            pills
        }
    }

    private var pills: some View {
        HStack(spacing: Theme.Spacing.sm) {
            if let onBack {
                BackCircleButton(action: onBack)
            }
            if let title, let onPrimary {
                Button(title, action: onPrimary)
                    .buttonStyle(.primary)
                    .disabled(!isEnabled)
            } else {
                Spacer(minLength: 0)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.xs)
    }
}
