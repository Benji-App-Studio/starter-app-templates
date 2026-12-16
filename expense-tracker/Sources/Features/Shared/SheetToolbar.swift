import SwiftUI

extension View {
    /// The planner sheet bar: a plain X on the left, the uppercase title in the middle, and an
    /// optional plain Save on the right. The items drop the shared glass capsule so the bar reads
    /// as part of the paper.
    func sheetBar(_ title: String, canSave: Bool = true, save: (() -> Void)? = nil,
                  close: @escaping () -> Void) -> some View {
        toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close", systemImage: "xmark", action: close)
                    .tint(Theme.ink)
            }
            .sharedBackgroundVisibility(.hidden)
            ToolbarItem(placement: .principal) {
                NavTitle(title)
            }
            if let save {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .fontWeight(.semibold)
                        .tint(Theme.accent)
                        .disabled(!canSave)
                }
                .sharedBackgroundVisibility(.hidden)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .paperBackground()
    }
}
