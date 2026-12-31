import PhotosUI
import SwiftUI

/// What the viewfinder shows when there is no live camera: why, and what to do instead.
struct ViewfinderMessage: View {
    let symbol: String
    let title: String
    let line: String
    let primary: (String, () -> Void)?
    @Binding var pickerItem: PhotosPickerItem?

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                Image(systemName: symbol)
                    .font(.system(size: 36))
                    .foregroundStyle(Theme.Darkroom.secondary)
                    .accessibilityHidden(true)
                VStack(spacing: Theme.Spacing.xs) {
                    Text(title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.Darkroom.ink)
                    Text(line)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.Darkroom.secondary)
                }
                .multilineTextAlignment(.center)
                VStack(spacing: Theme.Spacing.xs) {
                    if let primary {
                        Button(primary.0, action: primary.1)
                            .font(.headline)
                            .foregroundStyle(Theme.Darkroom.background)
                            .frame(maxWidth: 260)
                            .frame(height: Theme.Size.tap)
                            .background(Theme.Darkroom.ink, in: .capsule)
                            .buttonStyle(PressStyle())
                    }
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Text("Pick a photo")
                            .font(.headline)
                            .foregroundStyle(Theme.Darkroom.ink)
                            .frame(maxWidth: 260)
                            .frame(height: Theme.Size.tap)
                            .background(Theme.Darkroom.control, in: .capsule)
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .padding(Theme.Spacing.lg)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .defaultScrollAnchor(.center, for: .alignment)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
