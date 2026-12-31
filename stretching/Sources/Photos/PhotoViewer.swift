import SwiftData
import SwiftUI

/// One progress photo, large, with its date and Delete.
struct PhotoViewer: View {
    let photo: ProgressPhoto
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var confirmsDelete = false

    var body: some View {
        NavigationStack {
            PhotoThumb(data: photo.imageData, side: PhotoFile.storedSide, contentMode: .fit)
                .clipShape(.rect(cornerRadius: Theme.Radius.card))
                .padding(Theme.Spacing.gutter)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityElement()
                .accessibilityLabel("Progress photo")
            .background(Theme.background)
            .navigationTitle(photo.takenAt.formatted(date: .long, time: .omitted))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } }
                ToolbarItem(placement: .destructiveAction) {
                    Button("Delete", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                }
            }
            .confirmationDialog("Delete this photo?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete photo", role: .destructive) {
                    context.delete(photo)
                    try? context.save()
                    dismiss()
                }
            }
        }
    }
}
