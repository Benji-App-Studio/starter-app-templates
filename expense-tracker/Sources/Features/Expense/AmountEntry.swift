import Foundation

/// The keypad's state on a sheet: the amount, the last refused key (shown as a plain message under
/// the amount) and counters that drive the haptics. Shared by the expense and limit sheets.
struct AmountEntry {
    private(set) var amount: AmountInput
    /// Why the last key was refused; cleared by the next key that is taken.
    private(set) var refusal: AmountInput.Rejection?
    /// Goes up on every refused key, so the warning haptic and the VoiceOver message repeat.
    private(set) var refusalCount = 0
    /// Goes up when hold-to-clear empties the amount.
    private(set) var clearCount = 0

    init(cents: Int) {
        amount = AmountInput(cents: cents)
    }

    var cents: Int { amount.cents }

    mutating func press(_ key: KeypadKey) {
        refusal = amount.apply(key)
        if refusal != nil { refusalCount += 1 }
    }

    mutating func clear() {
        guard !amount.isEmpty else { return }
        amount.clear()
        refusal = nil
        clearCount += 1
    }
}
