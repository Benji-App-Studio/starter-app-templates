import SwiftUI

/// The "Next" pill that ends a question, sitting a clear gap below the last field.
struct NextButton: View {
    var title = "Next"
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        PrimaryButton(title: title, isEnabled: isEnabled, action: action)
            .padding(.top, Theme.Spacing.section + Theme.Spacing.xs)
    }
}
