import SwiftUI

extension View {
    /// Words that change while the line is pulled change in one step. Two words that blend into each
    /// other cannot be read.
    func switchesAtOnce() -> some View {
        transaction { $0.animation = nil }
    }
}
