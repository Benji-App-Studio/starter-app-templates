import SwiftUI

struct SectionTitleAccessory: View {
    let text: String?

    var body: some View {
        if let text {
            Text(text)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
                .lineLimit(1)
        }
    }
}
