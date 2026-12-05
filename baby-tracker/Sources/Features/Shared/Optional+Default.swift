import Foundation

extension Optional {
    /// A non-optional view of an optional: reads the fallback while nil, and writing sets the value.
    subscript(default fallback: Wrapped) -> Wrapped {
        get { self ?? fallback }
        set { self = newValue }
    }
}
