import SwiftUI

/// The line under the typed amount that says why a key did nothing ("Two decimal places at most").
/// Its height is always reserved, so the keypad never moves when a message comes or goes.
struct KeypadMessage: View {
    let refusal: AmountInput.Rejection?
    /// Changes with every refused key, so the same message is announced again.
    let count: Int
    let currency: String

    var body: some View {
        let message = refusal?.message(currency: currency)

        Text(message ?? AmountInput.Rejection.tooManyDecimals.message(currency: currency))
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.over)
            .monospacedDigit()
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .frame(maxWidth: .infinity)
            .opacity(message == nil ? 0 : 1)
            .animation(Motion.quick, value: refusal)
            .accessibilityHidden(message == nil)
            .onChange(of: count) {
                if let message {
                    AccessibilityNotification.Announcement(message).post()
                }
            }
    }
}
