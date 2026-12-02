import SwiftUI

/// Under the name field: why Save is off while the name is empty (quiet until the person has typed,
/// then flagged), or that the 40-character limit was reached.
struct NameFooter: View {
    let isEmpty: Bool
    let isFlagged: Bool
    let hitLimit: Bool
    let limit: Int

    var body: some View {
        if isEmpty {
            FormMessage(
                text: "Give the habit a name to save it.",
                symbol: isFlagged ? "exclamationmark.circle.fill" : "info.circle",
                isError: isFlagged
            )
        } else if hitLimit {
            FormMessage(text: "Names stop at \(limit) characters.", symbol: "info.circle")
        }
    }
}
