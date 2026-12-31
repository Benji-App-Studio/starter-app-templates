extension String {
    /// The same words with a capital at the start: "wet + dirty" as the first words of a line.
    var sentenceStart: String { prefix(1).uppercased() + dropFirst() }
}
