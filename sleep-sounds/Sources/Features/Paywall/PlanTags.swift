import SwiftUI

/// The plan's badge ("Best value") and its saving, beside the price or, at large text, under it.
struct PlanTags: View {
    let badge: String?
    let savingsPercent: Int?
    let alignment: HorizontalAlignment

    var body: some View {
        if badge != nil || savingsPercent != nil {
            VStack(alignment: alignment, spacing: Theme.Spacing.xxs) {
                if let badge {
                    Text(badge)
                        .font(Theme.Typeface.caption.weight(.medium))
                        .foregroundStyle(Theme.ink)
                }
                if let savingsPercent {
                    Text("Save \(savingsPercent)%")
                        .font(Theme.Typeface.caption)
                        .monospacedDigit()
                        .foregroundStyle(Theme.secondary)
                }
            }
        }
    }
}
