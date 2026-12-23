import SwiftData
import SwiftUI

/// A board photo up close: write a caption ("Run my first 10k") or take it off the board.
struct VisionPhotoEditor: View {
    let photo: VisionPhoto
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var caption = ""
    @State private var confirmsDelete = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    PhotoView(data: photo.data, maxPixel: 1200)
                        .aspectRatio(0.8, contentMode: .fit)
                        .clipShape(.rect(cornerRadius: Theme.Radius.card))
                    TextField("Add a caption", text: $caption, axis: .vertical)
                        .font(Theme.Typeface.body)
                        .lineLimit(1...3)
                        .padding(Theme.Spacing.md)
                        .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
                    TextLinkButton(title: "Remove from board", role: .destructive) { confirmsDelete = true }
                }
                .padding(Theme.Spacing.gutter)
            }
            .background(Backdrop())
            .navigationTitle(photo.section?.name ?? "Photo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        photo.caption = caption.trimmingCharacters(in: .whitespacesAndNewlines)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .confirmationDialog("Remove this photo?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Remove", role: .destructive) {
                    context.delete(photo)
                    dismiss()
                }
            } message: {
                Text("It leaves the board only. Your photo library is not touched.")
            }
            .onAppear { caption = photo.caption }
        }
    }
}
