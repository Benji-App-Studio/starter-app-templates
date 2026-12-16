import SwiftUI

/// The tinted "last side" label above the side a feed should not start on.
struct LastSideTag: View {
    let tint: Color

    var body: some View {
        Text("last side")
            .font(.system(.body, design: .serif))
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity, minHeight: 30)
            .background(tint, in: .rect(cornerRadius: 2))
    }
}
