import SwiftUI

/// "Track your progress!": the first and the latest progress photo under a wipe slider. Until
/// there are two photos it shows sample portraits, marked as a demonstration.
struct ProgressCompareCard: View {
    let first: DiaryEntry?
    let latest: DiaryEntry?
    let onTakePhoto: () -> Void

    @State private var firstImage: UIImage?
    @State private var latestImage: UIImage?

    private var dayCount: Int {
        guard let first, let latest else { return 1 }
        return (Calendar.current.dateComponents([.day], from: first.day, to: latest.day).day ?? 0) + 1
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            if let firstImage, let latestImage {
                CompareSlider(before: Image(uiImage: firstImage), after: Image(uiImage: latestImage),
                              beforeLabel: "Day 1", afterLabel: "Day \(dayCount)")
            } else {
                CompareSlider(before: Image(Art.before(1)), after: Image(Art.after(1)), beforeLabel: "Day 1", afterLabel: "Day 7")
                    .overlay(alignment: .top) {
                        Text("Demonstration")
                            .font(Theme.Typeface.badge)
                            .foregroundStyle(Theme.onArt)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .padding(.vertical, Theme.Spacing.xxs)
                            .background(Theme.scrim.opacity(0.55), in: .capsule)
                            .padding(.top, Theme.Spacing.sm)
                            // A tag on a picture: it stays small so it never covers the faces, like
                            // the slider's own Day tags.
                            .dynamicTypeSize(...Theme.illustrationTypeLimit)
                    }
                Text(first == nil ? "Take a photo to start your own comparison." : "One more photo on another day and your own comparison appears here.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
            PrimaryButton(title: "Take a Photo Now!", action: onTakePhoto)
        }
        .card()
        .task(id: [first?.selfieFile, latest?.selfieFile]) {
            firstImage = first?.selfieFile.flatMap(SelfieStore.image)
            latestImage = latest?.selfieFile.flatMap(SelfieStore.image)
        }
    }
}
