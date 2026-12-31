import SwiftUI

/// The app: Roll, Collage, Camera, Mixes and Films, with the camera in the
/// middle. The editor, collage maker and paywall cover the tabs when asked for in `StudioModel`.
struct MainView: View {
    @Environment(StudioModel.self) private var studio
    @Environment(AppModel.self) private var model
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        @Bindable var studio = studio
        TabStrip()
        .toast($studio.toast)
        .fullScreenCover(item: $studio.editor) { request in
            EditorView(request: request)
                .appColorScheme(isDarkroom: true)
        }
        .fullScreenCover(item: $studio.collage) { start in
            CollageEditorView(start: start)
                .appColorScheme(isDarkroom: true)
        }
        .sheet(isPresented: $studio.paywallShown) {
            PaywallView { studio.paywallShown = false }
                .appColorScheme(presenterScheme: colorScheme)
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { studio.paywallShown = false }
        }
    }
}
