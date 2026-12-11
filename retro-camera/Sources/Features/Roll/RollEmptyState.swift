import PhotosUI
import SwiftUI

/// One drawn object, one sentence, one action (plus importing, which every photo app needs).
struct RollEmptyState: View {
    @Binding var pickerItem: PhotosPickerItem?
    let openCamera: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Image("camera-pocket")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 220)
                    .accessibilityHidden(true)
                VStack(spacing: Theme.Spacing.xs) {
                    Text("Your roll is empty")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    Text("Shoot something, or bring in a photo and give it a film.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                }
                VStack(spacing: Theme.Spacing.sm) {
                    PrimaryButton(title: "Open the camera", action: openCamera)
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Text("Edit a photo")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .frame(height: Theme.Size.primaryButton)
                            .foregroundStyle(Theme.ink)
                            .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.section)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}
