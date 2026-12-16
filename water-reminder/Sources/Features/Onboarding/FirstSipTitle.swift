import SwiftUI

/// "Log your first drink", the heading of the first-sip screen.
struct FirstSipTitle: View {
    var body: some View {
        Text("Log your first drink")
            .font(Theme.Typeface.display)
            .foregroundStyle(Theme.ink)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(Theme.Scale.hero)
            .lineLimit(2)
    }
}
