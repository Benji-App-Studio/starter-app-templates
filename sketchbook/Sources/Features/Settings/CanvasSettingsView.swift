import SwiftUI

/// How the canvas behaves and how exports look.
struct CanvasSettingsView: View {
    @Environment(AppModel.self) private var model
    @State private var confirmsReset = false
    @State private var toast: Toast?

    var body: some View {
        @Bindable var model = model
        Form {
            Section {
                Toggle("Two-finger tap to undo", isOn: $model.twoFingerUndo)
            } footer: {
                Text("Tap the page with two fingers to take back the last stroke.")
            }
            Section {
                Toggle("Export with paper colour", isOn: $model.exportWithPaper)
            } footer: {
                Text("On keeps the warm paper and its ruling in images and PDFs. Off exports on plain white.")
            }
            Section {
                Picker("New journals start with", selection: $model.defaultTemplate) {
                    ForEach(PageTemplate.allCases) { Text($0.title).tag($0) }
                }
            }
            Section {
                Button("Reset colour palettes", systemImage: "paintpalette", role: .destructive) { confirmsReset = true }
            } footer: {
                Text("Brings back the starting palettes and removes the ones you made.")
            }
        }
        .tint(Theme.accent)
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Canvas settings")
        .toast($toast)
        .confirmationDialog("Reset colour palettes?", isPresented: $confirmsReset, titleVisibility: .visible) {
            Button("Reset palettes", role: .destructive) {
                model.resetPalettes()
                toast = Toast(symbol: "checkmark.circle.fill", text: "Palettes reset")
            }
        }
    }
}
