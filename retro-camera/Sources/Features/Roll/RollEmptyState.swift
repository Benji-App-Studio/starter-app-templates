import PhotosUI
import SwiftUI

/// A card with one line, a sticker, and the two ways to fill the roll.
struct RollEmptyState: View {
    @Binding var pickerItem: PhotosPickerItem?
    let openCamera: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            VStack(spacing: Theme.Spacing.xs) {
                Text("Nothing developed yet")
                    .font(.system(.title2, design: .serif, weight: .bold).italic())
                    .foregroundStyle(Theme.ink)
                Text("Shoot a frame, or bring in a photo and give it a film. Your prints land here.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink.opacity(0.75))
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.xl)
            .frame(maxWidth: .infinity)
            .background(Theme.accent.opacity(0.14), in: .rect(cornerRadius: Theme.Radius.sheet))
            .overlay(alignment: .topTrailing) {
                Sticker(kind: .star, width: 46, angle: 14)
                    .offset(x: 6, y: -16)
            }
            .overlay(alignment: .topLeading) {
                Sticker(kind: .tapeCream, width: 70, angle: -24)
                    .offset(x: -10, y: -12)
            }

            VStack(spacing: Theme.Spacing.sm) {
                PrimaryButton(title: "Open the camera", action: openCamera)
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Text("Edit a photo")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: Theme.Size.primaryButton)
                        .foregroundStyle(Theme.ink)
                        .background(Theme.surface, in: .capsule)
                        .overlay(Capsule().strokeBorder(Theme.hairline))
                }
                .buttonStyle(PressStyle())
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.md)
    }
}
