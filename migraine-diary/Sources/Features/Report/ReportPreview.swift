import SwiftUI

/// The finished PDF, with a reminder of what it is.
struct ReportPreview: View {
    let url: URL

    var body: some View {
        VStack(spacing: 0) {
            PDFKitView(url: url)
            Text("Share it by message, email or AirDrop with the button at the top.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .padding(Theme.Spacing.md)
        }
    }
}
