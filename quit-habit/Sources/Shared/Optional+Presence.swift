extension Optional {
    /// For alerts bound to an optional: true while there is a value; setting it to false clears it.
    var isPresent: Bool {
        get { self != nil }
        set { if !newValue { self = nil } }
    }
}
