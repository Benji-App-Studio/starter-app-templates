import SwiftUI

/// Gives the views below it the present minute, and moves it on: each minute, and when you come back
/// to the app.
struct NowClock: ViewModifier {
    @State private var now = Date.now
    @Environment(\.scenePhase) private var scenePhase

    func body(content: Content) -> some View {
        content
            .environment(\.now, now)
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { now = .now }
            }
            .task {
                while !Task.isCancelled {
                    let second = Calendar.current.component(.second, from: .now)
                    try? await Task.sleep(for: .seconds(max(1, 60 - second)))
                    now = .now
                }
            }
    }
}
