import SwiftUI

/// Close, undo, redo, the page badge, share and the page menu.
struct CanvasTopBar: View {
    let controller: CanvasController
    let canAddPhotos: Bool
    let onClose: () -> Void
    let onShareImage: () -> Void
    let onSharePDF: () -> Void
    let onSaveToPhotos: () -> Void
    let onAddPhoto: () -> Void
    let onDeletePage: () -> Void
    @State private var ruling: PageTemplate = .plain

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            CircleButton(systemImage: "xmark", label: "Close", style: .studio, action: onClose)
            CircleButton(systemImage: "arrow.uturn.backward", label: "Undo", style: .studio) { controller.undo() }
                .disabled(!controller.canUndo)
                .opacity(controller.canUndo ? 1 : 0.35)
            CircleButton(systemImage: "arrow.uturn.forward", label: "Redo", style: .studio) { controller.redo() }
                .disabled(!controller.canRedo)
                .opacity(controller.canRedo ? 1 : 0.35)
            Spacer(minLength: 0)
            pageBadge
            Spacer(minLength: 0)
            Menu {
                Button("Share page as image", systemImage: "photo", action: onShareImage)
                Button("Share journal as PDF", systemImage: "doc.richtext", action: onSharePDF)
                Button("Save page to Photos", systemImage: "square.and.arrow.down", action: onSaveToPhotos)
            } label: {
                menuLabel("square.and.arrow.up")
            }
            .accessibilityLabel("Share")
            Menu {
                Button(canAddPhotos ? "Add photo" : "Add photo (Pro)", systemImage: "photo.badge.plus", action: onAddPhoto)
                if !(controller.page?.photos.isEmpty ?? true) {
                    Button("Move photos", systemImage: "arrow.up.and.down.and.arrow.left.and.right") { controller.beginPhotoAdjust() }
                }
                Picker("Page ruling", systemImage: "squareshape.split.3x3", selection: $ruling) {
                    ForEach(PageTemplate.allCases) { template in
                        Label(template.title, systemImage: template.symbol).tag(template)
                    }
                }
                .pickerStyle(.menu)
                Button("Fit page", systemImage: "arrow.down.right.and.arrow.up.left") { controller.canvas?.fitPage(animated: true) }
                Divider()
                Button("New page", systemImage: "plus.rectangle.portrait") { controller.addPage() }
                Button("Delete page", systemImage: "trash", role: .destructive, action: onDeletePage)
            } label: {
                menuLabel("ellipsis")
            }
            .accessibilityLabel("Page options")
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.xs)
        .animation(Motion.quick, value: controller.canUndo)
        .animation(Motion.quick, value: controller.canRedo)
        .animation(Motion.quick, value: controller.pageLabel)
        .sensoryFeedback(.impact(weight: .light, intensity: 0.6), trigger: controller.historySteps)
        .onChange(of: controller.page?.id, initial: true) {
            ruling = controller.page?.template ?? .plain
        }
        .onChange(of: ruling) { _, template in
            if controller.page?.template != template { controller.setTemplate(template) }
        }
    }

    private var pageBadge: some View {
        Menu {
            Button("Previous page", systemImage: "chevron.left") { controller.turn(by: -1) }
                .disabled(!controller.hasPreviousPage)
            Button("Next page", systemImage: "chevron.right") { controller.turn(by: 1) }
                .disabled(!controller.hasNextPage)
            Button("New page", systemImage: "plus") { controller.addPage() }
        } label: {
            Text(controller.pageLabel)
                .font(Theme.Typeface.caption.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(Theme.studioInk)
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(minHeight: 32)
                .background(Theme.studioRaised, in: .capsule)
                .frame(minHeight: Theme.Size.tap)
                .contentTransition(.numericText())
        }
        .accessibilityLabel("Page \(controller.pageLabel)")
        .accessibilityHint("Opens page navigation")
    }

    private func menuLabel(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(Theme.studioInk)
            .frame(width: Theme.Size.tap, height: Theme.Size.tap)
            .background(Theme.studioRaised, in: .circle)
    }
}
