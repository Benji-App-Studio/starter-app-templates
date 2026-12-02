import SwiftUI

/// The line under the mix name: what is wrong and how to fix it, or the length limit once reached.
/// It keeps one line of height when empty, so the field never jumps.
struct FieldMessage: View {
    let issue: MixNameIssue?
    let isAtLimit: Bool

    var body: some View {
        Group {
            if let issue {
                Label(issue.message, systemImage: "exclamationmark.circle")
                    .foregroundStyle(Theme.ink)
            } else if isAtLimit {
                Text("Names stop at \(SaveMixSheet.maxLength) characters.")
                    .foregroundStyle(Theme.muted)
            } else {
                Text(" ")
                    .accessibilityHidden(true)
            }
        }
        .font(Theme.Typeface.caption)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentTransition(.opacity)
        .animation(Motion.quick, value: issue)
    }
}
