import SwiftUI

struct NoPaymentLine: View {
    var body: some View {
        Label("No payment due now", systemImage: "checkmark")
            .font(Theme.Typeface.callout.weight(.semibold))
            .foregroundStyle(Theme.ink)
    }
}
