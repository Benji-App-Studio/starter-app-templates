import SwiftUI

/// The app: Roll, Collage, Camera, Mixes and Films, in the reference's order with the camera in the
/// middle. The editor, collage maker and paywall cover the tabs when asked for in `StudioModel`.
struct MainView: View {
    @Environment(StudioModel.self) private var studio
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var studio = studio
        TabView(selection: $studio.tab) {
            Tab("Roll", systemImage: "photo.stack", value: AppTab.roll) {
                RollView()
            }
            Tab("Collage", systemImage: "square.grid.2x2", value: AppTab.collage) {
                CollageView()
            }
            Tab("Camera", systemImage: "camera.aperture", value: AppTab.camera) {
                CameraView(isActive: studio.tab == .camera && studio.editor == nil)
            }
            Tab("Mixes", systemImage: "slider.horizontal.3", value: AppTab.mixes) {
                MixesView()
            }
            Tab("Films", systemImage: "film", value: AppTab.films) {
                FilmsView()
            }
        }
        .fullScreenCover(item: $studio.editor) { request in
            EditorView(request: request)
                .environment(model)
                .environment(studio)
        }
        .fullScreenCover(item: $studio.collage) { start in
            CollageEditorView(layout: start.layout, paper: start.paper, filmID: start.filmID)
        }
        .sheet(isPresented: $studio.paywallShown) {
            PaywallView { studio.paywallShown = false }
        }
        .overlay(alignment: .top) {
            if let toast = studio.toast {
                ToastBanner(text: toast)
                    .padding(.top, Theme.Spacing.xs)
                    .transition(.opacity)
                    .task(id: toast) {
                        try? await Task.sleep(for: .seconds(2))
                        studio.toast = nil
                    }
            }
        }
        .animation(Motion.step, value: studio.toast)
        .onChange(of: model.entitled) { _, entitled in
            if entitled { studio.paywallShown = false }
        }
    }
}
