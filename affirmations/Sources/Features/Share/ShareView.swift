import Photos
import SwiftData
import SwiftUI

/// The share screen: a preview of the card, five tools under it, and the system share sheet.
struct ShareView: View {
    let card: SharedCard
    @Environment(FeedSettings.self) private var settings
    @Environment(Speaker.self) private var speaker
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var toast: Toast?
    @State private var notice: Notice?
    @State private var rendered: Image?
    @State private var isSaving = false
    @State private var addsToCollection = false
    @State private var saves = 0

    private var watermark: Bool { settings.state.watermark }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            SheetHeader(title: "", leading: .close { dismiss() })
                .frame(height: Theme.Size.tapTarget)

            ShareCardView(card: card, watermark: watermark)
                .clipShape(.rect(cornerRadius: Theme.Radius.card))
                .overlay { RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(Theme.hairline) }
                .shadow(color: .black.opacity(0.12), radius: 16, y: 6)
                .scaleEffect(previewScale, anchor: .center)
                .frame(width: Theme.Size.shareCard.width * previewScale, height: Theme.Size.shareCard.height * previewScale)
                .frame(maxHeight: .infinity)
                .animation(Motion.quick, value: watermark)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(card.item.text)

            HStack(alignment: .top, spacing: 0) {
                ShareTool(title: "Save image", symbol: "square.and.arrow.down", isBusy: isSaving, action: save)
                ShareTool(title: "Copy text", symbol: "doc.on.doc", action: copy)
                ShareTool(title: "Add to collection", symbol: "bookmark") { addsToCollection = true }
                ShareTool(title: watermark ? "Hide watermark" : "Show watermark", symbol: watermark ? "drop.degreesign.slash" : "drop") {
                    settings.state.watermark.toggle()
                }
                ShareTool(title: "Read aloud", symbol: "speaker.wave.2") {
                    speaker.toggle(card.item.text, voiceID: settings.state.voiceID)
                }
            }

            if let rendered {
                ShareLink(item: rendered, message: Text(card.item.text), preview: SharePreview(card.item.text, image: rendered)) {
                    Label("Share", systemImage: "square.and.arrow.up")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.onAction)
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Size.primaryButton)
                        .background(Theme.action, in: .rect(cornerRadius: Theme.Radius.button))
                }
                .buttonStyle(PressStyle())
            } else {
                PrimaryButton(title: "Share", isLoading: true) {}
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.md)
        .background(Theme.background)
        .ignoresSafeArea(.keyboard)
        .toast($toast)
        .noticeAlert($notice)
        .sheet(isPresented: $addsToCollection) {
            AddToCollectionSheet(item: card.item)
        }
        .sensoryFeedback(.success, trigger: saves)
        .sensoryFeedback(.impact(weight: .light), trigger: watermark)
        .task(id: watermark) { rendered = render().map(Image.init(uiImage:)) }
        .onDisappear { speaker.stop() }
    }

    /// The preview is the share card scaled down to leave room for the tools.
    private var previewScale: CGFloat { 0.78 }

    private func render() -> UIImage? {
        let renderer = ImageRenderer(content: ShareCardView(card: card, watermark: watermark))
        renderer.scale = 3
        return renderer.uiImage
    }

    private func copy() {
        UIPasteboard.general.string = card.item.text
        toast = Toast(symbol: "doc.on.doc", message: "Text copied")
    }

    private func save() {
        guard !isSaving, let image = render() else { return }
        isSaving = true
        Task {
            defer { isSaving = false }
            let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
            guard status == .authorized || status == .limited else {
                notice = Notice(title: "Photos access is off", message: "Allow \(AppConfig.name) to add photos in the Settings app, then save again.")
                return
            }
            do {
                try await PhotoSaver.save(image)
                saves += 1
                toast = Toast(symbol: "checkmark.circle", message: "Image saved")
            } catch {
                notice = Notice(title: "Could not save", message: "The image was not added to Photos. Try again.")
            }
        }
    }
}

/// One round tool with its caption underneath.
private struct ShareTool: View {
    let title: String
    let symbol: String
    var isBusy = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                ZStack {
                    Circle().fill(Theme.surface)
                    Circle().strokeBorder(Theme.hairline)
                    if isBusy {
                        ProgressView().tint(Theme.ink)
                    } else {
                        Image(systemName: symbol)
                            .font(.body)
                            .contentTransition(.symbolEffect(.replace))
                    }
                }
                .frame(width: 48, height: 48)
                Text(title)
                    .font(Theme.Typeface.label)
                    .multilineTextAlignment(.center)
                    .lineLimit(2, reservesSpace: true)
            }
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(isBusy)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
