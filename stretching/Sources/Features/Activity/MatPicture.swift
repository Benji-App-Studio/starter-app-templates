import SwiftUI
import UniformTypeIdentifiers

/// The picture you share: your mat with how many classes are in it. It is drawn when you share it.
struct MatPicture: Transferable {
    let stripes: [MatStripe]
    let classes: Int
    let minutes: Int

    @MainActor init(sessions: [ClassSession]) {
        stripes = MatHistory(sessions: sessions, limit: 60).stripes
        classes = sessions.count
        minutes = StretchStats(sessions: sessions).minutes
    }

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { picture in
            try await picture.png()
        }
        .suggestedFileName("My mat.png")
    }

    @MainActor private func png() throws -> Data {
        let renderer = ImageRenderer(content: MatPictureView(picture: self))
        renderer.scale = 3
        guard let data = renderer.uiImage?.pngData() else { throw CocoaError(.fileWriteUnknown) }
        return data
    }
}

private struct MatPictureView: View {
    let picture: MatPicture

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            WovenMat(stripes: picture.stripes, fringe: 8)
                .frame(height: 210)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(picture.classes == 1 ? "1 class" : "\(picture.classes) classes")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.ink)
                Text(picture.minutes == 1 ? "1 minute on my mat" : "\(picture.minutes) minutes on my mat")
                    .font(.system(size: 17))
                    .foregroundStyle(Theme.secondary)
            }
            Text(AppConfig.name)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.accent)
        }
        .padding(28)
        .frame(width: 360)
        .background(Theme.background)
        .environment(\.colorScheme, .light)
    }
}
