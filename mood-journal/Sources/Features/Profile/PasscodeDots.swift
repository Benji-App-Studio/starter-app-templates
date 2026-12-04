import SwiftUI

/// Four dots that fill as digits are typed.
struct PasscodeDots: View {
    let filled: Int

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            ForEach(0..<PasscodeStore.length, id: \.self) { index in
                Circle()
                    .fill(index < filled ? Theme.plum : .clear)
                    .stroke(Theme.plum, lineWidth: 2)
                    .frame(width: Theme.Size.passcodeDot, height: Theme.Size.passcodeDot)
            }
        }
        .animation(Motion.quick, value: filled)
        .accessibilityElement()
        .accessibilityLabel("\(filled) of \(PasscodeStore.length) digits entered")
    }
}
