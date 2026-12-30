import SwiftUI

/// `centeredDialog` for an optional item. The item is held while the card fades out, so its words
/// and buttons never change on the way.
struct ItemDialogModifier<Item>: ViewModifier {
    @Binding var item: Item?
    let title: String
    let message: (Item) -> String
    let actions: (Item) -> [DialogAction]
    @State private var held: Item?
    @State private var isPresented = false

    func body(content: Content) -> some View {
        content
            .onChange(of: item != nil) { _, shows in
                guard shows else { return }
                held = item
                isPresented = true
            }
            .onChange(of: isPresented) { _, shows in if !shows { item = nil } }
            .centeredDialog(isPresented: $isPresented, title: title,
                            message: held.map(message) ?? "", actions: held.map(actions) ?? [])
    }
}
