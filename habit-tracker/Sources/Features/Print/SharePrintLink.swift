import SwiftUI

/// Shares a finished print as a picture. The picture is made on the phone when it is needed.
struct SharePrintLink: View {
    let print: FinishedSheet
    @State private var picture: Image?

    var body: some View {
        Group {
            if let picture {
                ShareLink(item: picture, preview: SharePreview("\(print.habitName), print \(print.number)", image: picture)) { label }
            } else {
                label.opacity(Theme.Opacity.disabled)
            }
        }
        .buttonStyle(PressStyle())
        .task(id: print) { picture = render() }
    }

    private var label: some View {
        Label("Share the print", systemImage: "square.and.arrow.up")
            .font(Theme.Typeface.label)
            .foregroundStyle(Theme.ink)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
    }

    private func render() -> Image? {
        let renderer = ImageRenderer(content: PrintPoster(print: print).environment(\.colorScheme, .light))
        renderer.scale = 3
        return renderer.uiImage.map(Image.init(uiImage:))
    }
}
