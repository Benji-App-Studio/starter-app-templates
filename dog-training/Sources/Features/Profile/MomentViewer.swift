import SwiftUI

/// One moment, large: the photo, its caption and date, and Delete. It takes copies of the values,
/// so nothing here reads the record after it is deleted.
struct MomentViewer: View {
    let photo: Data
    let caption: String
    let date: Date
    let onDelete: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var confirmsDelete = false

    var body: some View {
        VStack(spacing: 0) {
            EditorHeader(title: "Moment", onClose: { dismiss() })
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    if let image = UIImage(data: photo) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .clipShape(.rect(cornerRadius: Theme.Radius.card))
                            .accessibilityLabel("Photo")
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        if !caption.isEmpty {
                            Text(caption)
                                .font(Theme.Typeface.title3)
                                .foregroundStyle(Theme.ink)
                        }
                        Text(date.formatted(date: .complete, time: .omitted))
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .scrollIndicators(.hidden)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                PrimaryButton(title: "Delete moment", fill: Theme.surface, ink: Theme.ink) { confirmsDelete = true }
                    // On the button, so the prompt opens next to it.
                    .confirmationDialog("Delete this moment?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                        // `onDelete` closes this sheet from the grid: a `dismiss()` here is lost while
                        // the prompt itself closes.
                        Button("Delete", role: .destructive, action: onDelete)
                        Button("Keep", role: .cancel) {}
                    } message: {
                        Text("The photo leaves the app. It stays in your photo library.")
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(Theme.background)
                    .dynamicTypeSize(...Theme.denseTypeLimit)
            }
        }
        .background(Theme.background.ignoresSafeArea())
    }
}
