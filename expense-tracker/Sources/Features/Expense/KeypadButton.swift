import SwiftUI

/// One key. The paper under it darkens a touch while pressed; nothing scales or springs.
struct KeypadButton: View {
    let key: KeypadKey
    let onKey: (KeypadKey) -> Void
    let onClear: () -> Void

    var body: some View {
        Button {
            onKey(key)
        } label: {
            Group {
                switch key {
                case .digit(let digit):
                    Text(String(digit))
                case .decimal:
                    Text(AmountInput.decimalSeparator)
                case .backspace:
                    Image(systemName: "delete.left")
                }
            }
            .font(Theme.Typeface.key)
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(RowPressStyle())
        .simultaneousGesture(
            LongPressGesture(minimumDuration: Motion.holdToClear).onEnded { _ in
                if key == .backspace { onClear() }
            },
            isEnabled: key == .backspace
        )
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint(key == .backspace ? "Hold to clear the amount" : "")
        .accessibilityActions {
            if key == .backspace {
                Button("Clear amount", action: onClear)
            }
        }
    }

    private var accessibilityLabel: String {
        switch key {
        case .digit(let digit): String(digit)
        case .decimal: AmountInput.decimalSeparator == "," ? "Decimal comma" : "Decimal point"
        case .backspace: "Delete"
        }
    }
}
