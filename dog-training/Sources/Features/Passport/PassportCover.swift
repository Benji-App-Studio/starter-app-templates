import SwiftUI

/// The front of the passport: mint cloth with a stitched edge, the dog's picture and name.
struct PassportCover: View {
    let stamps: Int

    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Spacer(minLength: 0)
            Image(systemName: "pawprint.fill")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(Theme.sun)
                .accessibilityHidden(true)
            Text("Training passport")
                .font(Theme.Typeface.title3)
                .foregroundStyle(.white)
            DogAvatar(size: Theme.Size.bigAvatar)
                .padding(.vertical, Theme.Spacing.xs)
            Text(model.dog.name)
                .font(Theme.Typeface.display)
                .foregroundStyle(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
            Text("\(stamps) of \(Library.courses.count) stamps")
                .font(Theme.Typeface.callout.weight(.semibold).monospacedDigit())
                .foregroundStyle(Theme.onSun)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xxs + 2)
                .background(Theme.sun, in: .capsule)
            Spacer(minLength: 0)
        }
        .multilineTextAlignment(.center)
        .padding(Theme.Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            ZStack(alignment: .leading) {
                Theme.passport
                // The spine.
                LinearGradient(colors: [.black.opacity(0.28), .clear], startPoint: .leading, endPoint: .trailing).frame(width: 22)
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(.white.opacity(0.5), style: StrokeStyle(lineWidth: 1.5, dash: [7, 5]))
                    .padding(.vertical, Theme.Spacing.sm)
                    .padding(.trailing, Theme.Spacing.sm)
                    .padding(.leading, Theme.Spacing.xl)
            }
        }
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
    }
}
