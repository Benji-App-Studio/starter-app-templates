import Foundation

extension Optional {
    /// True while a value is set; writing false clears it. Lets an optional drive an `isPresented` dialog.
    var isPresent: Bool {
        get { self != nil }
        set { if !newValue { self = nil } }
    }
}
