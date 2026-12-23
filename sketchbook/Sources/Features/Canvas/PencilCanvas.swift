import PencilKit
import SwiftUI

/// The PencilKit canvas for the controller's current page.
struct PencilCanvas: UIViewRepresentable {
    let controller: CanvasController
    let twoFingerUndo: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(controller: controller)
    }

    func makeUIView(context: Context) -> QuireCanvasView {
        let canvas = QuireCanvasView()
        canvas.delegate = context.coordinator
        canvas.onPageFrame = { [weak controller] frame in
            if controller?.pageFrame != frame { controller?.pageFrame = frame }
        }
        let undoTap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.twoFingerTap))
        undoTap.numberOfTouchesRequired = 2
        canvas.addGestureRecognizer(undoTap)
        context.coordinator.undoTap = undoTap
        controller.canvas = canvas
        return canvas
    }

    func updateUIView(_ canvas: QuireCanvasView, context: Context) {
        let coordinator = context.coordinator
        coordinator.undoTap?.isEnabled = twoFingerUndo
        canvas.drawingPolicy = .anyInput
        canvas.tool = controller.pkTool
        canvas.isUserInteractionEnabled = !controller.isAdjustingPhotos
        _ = controller.photoVersion

        guard let page = controller.page else { return }
        if coordinator.loadedPageID != page.id {
            coordinator.loadedPageID = page.id
            coordinator.isLoading = true
            canvas.drawing = page.drawing
            coordinator.isLoading = false
            canvas.clearHistory()
            canvas.fitPage(animated: false)
            controller.refreshUndoState()
        }
        canvas.underlay.apply(
            template: page.template,
            photos: page.sortedPhotos.map { PageUnderlayView.Photo(id: $0.id, data: $0.imageData, frame: $0.unitFrame) }
        )
    }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        let controller: CanvasController
        var loadedPageID: UUID?
        var isLoading = false
        weak var undoTap: UITapGestureRecognizer?

        init(controller: CanvasController) {
            self.controller = controller
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            (canvasView as? QuireCanvasView)?.syncGeometry()
            guard !isLoading else { return }
            controller.drawingChanged(canvasView.drawing)
        }

        func scrollViewDidZoom(_ scrollView: UIScrollView) {
            (scrollView as? QuireCanvasView)?.syncGeometry()
        }

        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            (scrollView as? QuireCanvasView)?.reportPageFrame()
        }

        @objc func twoFingerTap() {
            controller.undo()
        }
    }
}
