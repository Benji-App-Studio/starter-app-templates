import SwiftUI

/// The in-app keypad: a ledger calculator, keys separated by hairline rules instead of buttons on
/// cards. No system keyboard, so the sheet never jumps. Holding delete clears the amount. The key
/// faces stop growing at the first accessibility text size so the digits never outgrow their rows.
struct Keypad: View {
    let onKey: (KeypadKey) -> Void
    let onClear: () -> Void

    private static let rows: [[KeypadKey]] = [
        [.digit(1), .digit(2), .digit(3)],
        [.digit(4), .digit(5), .digit(6)],
        [.digit(7), .digit(8), .digit(9)],
        [.decimal, .digit(0), .backspace],
    ]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Self.rows.indices, id: \.self) { row in
                Rule()
                HStack(spacing: 0) {
                    ForEach(Self.rows[row].indices, id: \.self) { column in
                        if column > 0 {
                            Rectangle()
                                .fill(Theme.rule)
                                .frame(width: Theme.Stroke.rule)
                                .accessibilityHidden(true)
                        }
                        KeypadButton(key: Self.rows[row][column], onKey: onKey, onClear: onClear)
                    }
                }
                .frame(height: Theme.Size.key)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
