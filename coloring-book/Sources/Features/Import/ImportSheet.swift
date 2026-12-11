import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

/// Bring in a picture to color: choose it from Photos or Files, crop it to a square, pick how it
/// becomes line work, then color it. Everything happens on the device.
struct ImportSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step = Step.pick
    @State private var item: PhotosPickerItem?
    @State private var showsFiles = false
    @State private var isLoading = false
    @State private var source: CGImage?
    @State private var cropped: CGImage?
    @State private var canvas: CanvasRequest?
    @State private var notice: Notice?

    private enum Step {
        case pick, crop, adjust
    }

    /// Longest edge a picture is decoded at. Plenty for a 1536 pixel page.
    private let maxPixels = 2400

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            header
            Group {
                switch step {
                case .pick:
                    pick
                case .crop:
                    if let source {
                        CropView(image: source) {
                            if let turned = PhotoInk.rotated(source) { self.source = turned }
                        } onNext: { rect in
                            cropped = PhotoInk.crop(source, to: rect, side: CanvasEngine.side)
                            if cropped != nil { step = .adjust }
                        }
                    }
                case .adjust:
                    if let cropped {
                        AdjustView(image: cropped) { ink in
                            canvas = CanvasRequest(source: .imported(ink))
                        }
                    }
                }
            }
            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.md)
        .background(Theme.background)
        .animation(Motion.step, value: step)
        .noticeAlert($notice)
        .onChange(of: item) { _, picked in
            guard let picked else { return }
            load { try await picked.loadTransferable(type: Data.self) }
        }
        .fileImporter(isPresented: $showsFiles, allowedContentTypes: [.image]) { result in
            guard case .success(let url) = result else { return }
            load {
                let scoped = url.startAccessingSecurityScopedResource()
                defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                return try Data(contentsOf: url)
            }
        }
        // The page is saved in My Work when the canvas closes, so the import is finished too.
        .canvasCover($canvas) { dismiss() }
    }

    private var header: some View {
        ZStack {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            HStack {
                if step != .pick {
                    CircleButton(systemImage: "chevron.left", label: "Back") {
                        step = step == .adjust ? .crop : .pick
                    }
                }
                Spacer()
                CircleButton(systemImage: "xmark", label: "Close") { dismiss() }
            }
        }
        .padding(.top, Theme.Spacing.md)
    }

    private var title: String {
        switch step {
        case .pick: "Import Image"
        case .crop: "Crop & Rotate"
        case .adjust: "Adjust"
        }
    }

    private var pick: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer(minLength: 0)
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 64, weight: .light))
                .foregroundStyle(Theme.accent)
                .frame(width: 180, height: 180)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                .overlay { RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(Theme.hairline) }
                .accessibilityHidden(true)
            Text("Load a picture and turn it into a page to color.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Spacer(minLength: 0)
            VStack(spacing: Theme.Spacing.sm) {
                PhotosPicker(selection: $item, matching: .images) {
                    ImportPill(title: "Load Photo", systemImage: "photo", isFilled: true)
                }
                .buttonStyle(PressStyle())
                Button {
                    showsFiles = true
                } label: {
                    ImportPill(title: "Browse Files", systemImage: "folder", isFilled: false)
                }
                .buttonStyle(PressStyle())
            }
            .disabled(isLoading)
            .opacity(isLoading ? 0.4 : 1)
            .overlay {
                if isLoading { ProgressView() }
            }
        }
    }

    private func load(_ fetch: @escaping () async throws -> Data?) {
        isLoading = true
        Task {
            defer {
                isLoading = false
                item = nil
            }
            guard let data = try? await fetch(), let image = ImageFiles.thumbnail(data, maxPixels: maxPixels) else {
                notice = Notice(title: "That picture did not open", message: "Try another one.")
                return
            }
            source = image
            step = .crop
        }
    }
}
