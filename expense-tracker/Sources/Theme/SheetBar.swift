import SwiftUI

extension View {
    /// The top of a sheet: close on the left, the title, and an optional Save on the right.
    func sheetBar(_ title: String, canSave: Bool = true, save: (() -> Void)? = nil,
                  close: @escaping () -> Void) -> some View {
        toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close", systemImage: "xmark", action: close)
                    .tint(Theme.ink)
            }
            ToolbarItem(placement: .principal) { BarTitle(title) }
            if let save {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .fontWeight(.semibold)
                        .tint(Theme.accentInk)
                        .disabled(!canSave)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .scrollEdgeEffectStyle(.soft, for: .top)
        .paperBackground()
    }
}

/// The title in the bar of a sheet or a pushed page.
struct BarTitle: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Theme.Typeface.heading)
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .accessibilityAddTraits(.isHeader)
    }
}
