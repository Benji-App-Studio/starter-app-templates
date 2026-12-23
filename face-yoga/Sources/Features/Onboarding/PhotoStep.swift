import SwiftData
import SwiftUI

/// The Day 1 photo. A picture is saved to today's diary entry; the X skips the step. With no
/// camera, or with access denied, the capture screen explains and offers the photo library.
struct PhotoStep: View {
    let caption: String
    let onNext: () -> Void

    @Environment(\.modelContext) private var context
    @State private var notice: Notice?

    var body: some View {
        SelfieCaptureView(caption: caption, closeLabel: "Skip", skipTitle: "Skip for now") { image in
            do {
                try Journal.savePhoto(image, for: .now, in: context)
                onNext()
            } catch {
                notice = Notice(title: "Photo not saved", message: error.localizedDescription)
            }
        } onClose: {
            onNext()
        }
        .noticeAlert($notice)
    }
}
