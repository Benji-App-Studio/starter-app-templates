import PhotosUI
import SwiftUI

/// One side of a card being written: words on the paper, and a picture beside them if it has one.
struct CardSideEditor: View {
    let title: String
    let prompt: String
    @Binding var side: CardSide
    @State private var picked: PhotosPickerItem?
    @State private var isLoading = false
    @State private var failed = false

    var body: some View {
        // Copies for the picker's label, which is built outside the main actor.
        let hasPhoto = side.photo != nil
        let isBusy = isLoading
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: 0)
                PhotosPicker(selection: $picked, matching: .images) {
                    ZStack {
                        Label(hasPhoto ? "Change" : "Picture", systemImage: "photo")
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .opacity(isBusy ? 0 : 1)
                        if isBusy { ProgressView() }
                    }
                    .foregroundStyle(Theme.accent)
                    .frame(minHeight: Theme.Size.tap)
                    .contentShape(.rect)
                }
                .disabled(isLoading)
                // Beside the title: larger words would break in two.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .accessibilityLabel(side.photo == nil ? "Add a picture to the \(title.lowercased())" : "Change the picture on the \(title.lowercased())")
            }
            .padding(.horizontal, Theme.Spacing.md)
            Rectangle().fill(Theme.ruled).frame(height: 1.5)
            if let photo = side.photo {
                CardPhoto(data: photo)
                    .frame(maxWidth: .infinity, maxHeight: 150)
                    .overlay(alignment: .topTrailing) { removeButton }
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.top, Theme.Spacing.md)
            }
            TextField(prompt, text: $side.text, axis: .vertical)
                .lineLimit(2...6)
                .autocorrectionDisabled()
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .padding(Theme.Spacing.md)
        }
        .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.row))
        .overlay { RoundedRectangle(cornerRadius: Theme.Radius.row).strokeBorder(Theme.hairline) }
        .animation(Motion.step, value: side.photo == nil)
        .task(id: picked) { await load() }
        .alert("This picture did not open", isPresented: $failed) {} message: {
            Text("Try another picture.")
        }
    }

    private var removeButton: some View {
        Button { side.photo = nil } label: {
            Label("Remove the picture", systemImage: "xmark")
                .labelStyle(.iconOnly)
                .font(.system(size: 12, weight: .heavy))
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(.black.opacity(0.6), in: .circle)
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .contentShape(.rect)
        }
    }

    private func load() async {
        guard let picked else { return }
        isLoading = true
        let data = try? await picked.loadTransferable(type: Data.self)
        let photo = if let data { await CardPicture.prepared(from: data) } else { Data?.none }
        isLoading = false
        // The same picture can be picked again after it was removed.
        self.picked = nil
        if let photo { side.photo = photo } else { failed = true }
    }
}
