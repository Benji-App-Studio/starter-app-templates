import SwiftUI

extension View {
    /// The planner sheet bar: an X on the left, the uppercase title in the middle.
    func sheetBar(_ title: String, close: @escaping () -> Void) -> some View {
        toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close", systemImage: "xmark", action: close)
            }
            ToolbarItem(placement: .principal) {
                NavTitle(title)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .paperBackground()
    }
}
