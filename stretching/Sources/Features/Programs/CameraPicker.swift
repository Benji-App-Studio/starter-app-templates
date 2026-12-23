import SwiftUI
import UIKit

/// The system camera, for taking a progress photo. Only offered on devices that have a camera.
struct CameraPicker: UIViewControllerRepresentable {
    let onCapture: (Data) -> Void
    let onClose: () -> Void

    static var isAvailable: Bool { UIImagePickerController.isSourceTypeAvailable(.camera) }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onCapture: onCapture, onDone: onClose)
    }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onCapture: (Data) -> Void
        let onDone: () -> Void

        init(onCapture: @escaping (Data) -> Void, onDone: @escaping () -> Void) {
            self.onCapture = onCapture
            self.onDone = onDone
        }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage, let data = image.jpegData(compressionQuality: 0.9) {
                onCapture(data)
            }
            onDone()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            onDone()
        }
    }
}
