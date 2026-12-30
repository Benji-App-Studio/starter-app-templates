import Foundation

extension Int {
    /// The number with its word: "1 move", "12 moves".
    func counted(_ word: String) -> String {
        self == 1 ? "1 \(word)" : "\(self) \(word)s"
    }
}
