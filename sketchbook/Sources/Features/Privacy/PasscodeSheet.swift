import SwiftUI

/// Four digits: unlocks private journals, or sets a new code (entered twice).
struct PasscodeSheet: View {
    enum Mode {
        case unlock
        case create
    }

    let mode: Mode
    let onSuccess: () -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var digits = ""
    @State private var firstEntry: String?
    @State private var message: String?
    @State private var shake = 0

    /// No side-to-side shake with Reduce Motion; the haptic and message still say it failed.
    private var shakeDistance: CGFloat { reduceMotion ? 0 : 10 }

    private var title: String {
        switch mode {
        case .unlock: "Enter your code"
        case .create: firstEntry == nil ? "Choose a 4-digit code" : "Enter it again"
        }
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            SheetHeader { dismiss() }
            Image(systemName: "lock.fill")
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(Theme.accent)
                .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.opacity)
                    .accessibilityAddTraits(.isHeader)
                Text(message ?? (mode == .unlock ? "Private journals open until you close the app." : "Keep it somewhere safe. It cannot be recovered, only reset."))
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(message == nil ? Theme.secondary : Theme.danger)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            HStack(spacing: Theme.Spacing.lg) {
                ForEach(0..<4, id: \.self) { index in
                    Circle()
                        .fill(index < digits.count ? Theme.ink : .clear)
                        .overlay { Circle().strokeBorder(Theme.ink, lineWidth: 1.5) }
                        .frame(width: 16, height: 16)
                }
            }
            .keyframeAnimator(initialValue: CGFloat.zero, trigger: shake) { content, offset in
                content.offset(x: offset)
            } keyframes: { _ in
                LinearKeyframe(shakeDistance, duration: 0.06)
                LinearKeyframe(-shakeDistance, duration: 0.08)
                LinearKeyframe(shakeDistance * 0.6, duration: 0.07)
                LinearKeyframe(0, duration: 0.06)
            }
            .accessibilityElement()
            .accessibilityLabel("\(digits.count) of 4 digits entered")
            keypad
            Spacer(minLength: 0)
        }
        .background(Theme.background)
        .presentationDetents([.large])
        .sensoryFeedback(.error, trigger: shake)
        .sensoryFeedback(.selection, trigger: digits.count)
    }

    private var keypad: some View {
        let keys = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", "⌫"]
        return LazyVGrid(columns: Array(repeating: GridItem(.fixed(78), spacing: Theme.Spacing.lg), count: 3), spacing: Theme.Spacing.md) {
            ForEach(keys, id: \.self) { key in
                if key.isEmpty {
                    Color.clear.frame(height: 64)
                } else {
                    Button { press(key) } label: {
                        Group {
                            if key == "⌫" {
                                Image(systemName: "delete.left")
                            } else {
                                Text(key)
                            }
                        }
                        .font(.system(.title2, design: .rounded, weight: .medium))
                        .foregroundStyle(Theme.ink)
                        .frame(width: 70, height: 70)
                        .background(key == "⌫" ? .clear : Theme.raised, in: .circle)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(key == "⌫" ? "Delete" : key)
                }
            }
        }
    }

    private func press(_ key: String) {
        if key == "⌫" {
            if !digits.isEmpty { digits.removeLast() }
            return
        }
        guard digits.count < 4 else { return }
        digits += key
        guard digits.count == 4 else { return }
        switch mode {
        case .unlock:
            if PasscodeStore.matches(digits) {
                onSuccess()
            } else {
                fail("That code is not right. Try again.")
            }
        case .create:
            if let first = firstEntry {
                if first == digits {
                    if PasscodeStore.save(digits) {
                        onSuccess()
                    } else {
                        firstEntry = nil
                        fail("The code could not be saved on this phone. Try again.")
                    }
                } else {
                    firstEntry = nil
                    fail("The codes did not match. Start again.")
                }
            } else {
                firstEntry = digits
                message = nil
                digits = ""
            }
        }
    }

    private func fail(_ text: String) {
        message = text
        digits = ""
        shake += 1
    }
}
