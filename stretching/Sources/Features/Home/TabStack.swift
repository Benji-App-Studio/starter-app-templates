import SwiftUI

/// One tab's navigation stack, with the shared header (your avatar, and the gear) and the routes every
/// tab can open (see `AppRoutes`).
struct TabStack<Content: View>: View {
    @ViewBuilder let content: Content
    @Environment(AppModel.self) private var model

    var body: some View {
        NavigationStack {
            content
                .background(Theme.background)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button { model.showsProfile = true } label: { UserAvatar() }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Profile")
                    }
                    .sharedBackgroundVisibility(.hidden)
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Settings", systemImage: "gearshape") { model.showsSettings = true }
                    }
                }
                .appRoutes()
        }
    }
}
