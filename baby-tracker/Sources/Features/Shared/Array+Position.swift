extension Array {
    /// One element by position that stays safe after the array shrinks: a row that is being removed reads
    /// `fallback` and its writes are dropped, instead of indexing past the end.
    subscript(at index: Int, fallback fallback: Element) -> Element {
        get { indices.contains(index) ? self[index] : fallback }
        set { if indices.contains(index) { self[index] = newValue } }
    }
}
