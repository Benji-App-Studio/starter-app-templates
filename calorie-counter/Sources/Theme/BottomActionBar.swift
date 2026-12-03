import SwiftUI

/// Back circle on the left, the primary button filling the rest. Either can be absent: single-select
/// steps show only the back circle, interstitials without history only the button.
struct BottomActionBar: View {
    var title: String?
    var isEnabled = true
    var onBack: (() -> Void)?
    var onPrimary: (() -> Void)?

    var body: some View {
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
