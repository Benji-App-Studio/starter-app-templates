import SwiftUI

/// The "…" menu: share the page as it is now, or see the how-to cards again.
struct CanvasMenuSheet: View {
    let shareURL: URL?
    let title: String
    let onTutorials: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SheetHeader(onClose: { dismiss() })
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                GroupLabel("Share")
                Group {
                    if let shareURL {
                        ShareLink(item: shareURL, preview: SharePreview(title)) {
                            row("Share", systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(PressStyle())
                    } else {
                        row("Preparing your picture", systemImage: "hourglass")
                            .opacity(0.5)
                    }
                }
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))

                GroupLabel("How to use \(AppConfig.name)")
                    .padding(.top, Theme.Spacing.md)
                RowButton(title: "Tutorials") {
                    dismiss()
                    onTutorials()
                }
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            }
            .padding(Theme.Spacing.md)
            Spacer(minLength: 0)
        }
        .background(Theme.well)
        .presentationDetents([.height(300)])
        .presentationDragIndicator(.visible)
    }

    private func row(_ title: String, systemImage: String) -> some View {
        HStack {
            Text(title)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
            Spacer()
            Image(systemName: systemImage)
                .font(.system(.body, weight: .medium))
                .foregroundStyle(Theme.secondary)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: Theme.Size.primaryButton)
        .contentShape(.rect)
    }
}
