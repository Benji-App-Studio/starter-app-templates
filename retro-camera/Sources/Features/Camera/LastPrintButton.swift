import SwiftUI

/// The newest print, as a small square that develops in when a shot lands.
struct LastPrintButton: View {
    let item: RollItem?
    let action: (RollItem) -> Void

    var body: some View {
        Button {
            if let item { action(item) }
        } label: {
            ZStack {
                Theme.Darkroom.control
                if let item {
                    StoredImage(url: RollFiles.thumbnail(item.id))
                        .id(item.id)
                }
            }
            .frame(width: 52, height: 52)
            .clipShape(.rect(cornerRadius: Theme.Radius.control))
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.control).stroke(Theme.Darkroom.ink.opacity(0.3)))
        }
        .buttonStyle(PressStyle())
        .disabled(item == nil)
        .accessibilityLabel(item == nil ? "No prints yet" : "Open the roll")
    }
}
