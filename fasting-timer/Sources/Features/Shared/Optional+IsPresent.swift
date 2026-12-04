import Foundation

extension Optional {
    /// True while a value is held; setting false clears it. Lets an optional drive a dialog.
    var isPresent: Bool {
        get { self != nil }
        set { if !newValue { self = nil } }
    }
}
