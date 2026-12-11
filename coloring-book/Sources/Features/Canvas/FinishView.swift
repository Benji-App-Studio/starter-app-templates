import SwiftData
import SwiftUI
import UIKit

/// Shown when the canvas is closed: the picture, a way to mark it finished, and Print, Save, Share.
/// The reference publishes to a community gallery here; this app keeps everything on the device.
struct FinishView: View {
    let preview: CGImage?
    let exportURL: URL?
    let work: Artwork
    let onKeepColoring: () -> Void
    let onClose: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.modelContext) private var context
    @State private var notice: Notice?
    @State private var toast: Toast?
    @State private var isSaving = false
    @State private var appeared = false

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            HStack {
                Spacer()
                CircleButton(systemImage: "xmark", label: "Close", action: onClose)
            }
            Spacer(minLength: 0)
            Theme.paper
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    if let preview {
                        Image(decorative: preview, scale: 1)
                            .resizable()
                            .interpolation(.high)
                            .scaledToFit()
                    }
                }
                .clipShape(.rect(cornerRadius: Theme.Radius.control))
                .shadow(color: .black.opacity(0.12), radius: 18, y: 8)
                .padding(.horizontal, Theme.Spacing.xl)
                .scaleEffect(appeared || reduceMotion ? 1 : Motion.presentScale)
                .opacity(appeared ? 1 : 0)
                .accessibilityLabel("Your picture")

            VStack(spacing: Theme.Spacing.xs) {
                Text(work.isFinished ? "Finished and saved in My Work." : "Looks great. Saved in My Work.")
                    .font(Theme.Typeface.section)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .contentTransition(.opacity)
                TextButton(title: "Keep coloring", action: onKeepColoring)
            }

            PillButton(title: work.isFinished ? "Finished" : "Mark as finished", systemImage: work.isFinished ? "checkmark" : nil, expands: false) {
                work.isFinished.toggle()
                try? context.save()
            }

            HStack(spacing: Theme.Spacing.xs) {
                small("Print", systemImage: "printer") { printPicture() }
                small("Save", systemImage: "square.and.arrow.down") { savePicture() }
                if let exportURL {
                    ShareLink(item: exportURL, preview: sharePreview) {
                        smallLabel("Share", systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .disabled(exportURL == nil || isSaving)
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
        .animation(Motion.quick, value: work.isFinished)
        .sensoryFeedback(.success, trigger: work.isFinished) { _, new in new }
        .noticeAlert($notice)
        .toast($toast)
        .onAppear {
            withAnimation(Motion.step) { appeared = true }
        }
    }

    private var sharePreview: SharePreview<Image, Never> {
        if let preview {
            SharePreview(work.title, image: Image(decorative: preview, scale: 1))
        } else {
            SharePreview(work.title, image: Image(systemName: "paintpalette"))
        }
    }

    private func small(_ title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            smallLabel(title, systemImage: systemImage)
        }
        .buttonStyle(PressStyle())
    }

    private func smallLabel(_ title: String, systemImage: String) -> some View {
        Label(title, systemImage: systemImage)
            .font(Theme.Typeface.callout.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.tap)
            .background(Theme.well, in: .capsule)
    }

    private func printPicture() {
        guard let exportURL else { return }
        let info = UIPrintInfo(dictionary: nil)
        info.outputType = .photo
        info.jobName = work.title
        let controller = UIPrintInteractionController.shared
        controller.printInfo = info
        controller.printingItem = exportURL
        controller.present(animated: true)
    }

    private func savePicture() {
        guard let exportURL else { return }
        isSaving = true
        Task {
            let outcome = await PhotoSaver.save(fileAt: exportURL)
            isSaving = false
            switch outcome {
            case .saved:
                toast = Toast(text: "Saved to Photos", systemImage: "checkmark")
            case .denied:
                notice = Notice(title: "Photos access is off", message: "Allow \(AppConfig.name) to add photos in Settings, then try again.")
            case .failed:
                notice = Notice(title: "Could not save", message: "The picture was not added to Photos. Try again.")
            }
        }
    }
}
