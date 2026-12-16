import SwiftUI

/// A big rounded claim where only the key words are in full ink; the rest is quieter.
/// Pass the sentence as parts; the ones marked `strong` carry the point.
struct StatementText: View {
    let parts: [(text: String, strong: Bool)]

    var body: some View {
        parts.reduce(Text("")) { result, part in
            Text("\(result)\(Text(part.text).foregroundStyle(part.strong ? Theme.ink : Theme.muted))")
        }
        .font(Theme.Typeface.statement)
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}
