import SwiftUI

/// One tab's navigation stack, with the shared header (avatar and name, gear) and the routes every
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
                        Button { model.showsProfile = true } label: {
                            HStack(spacing: Theme.Spacing.xs) {
                                UserAvatar()
                                Text(model.displayName)
                                    .font(Theme.Typeface.headline)
                                    .foregroundStyle(Theme.ink)
                                    .lineLimit(1)
                            }
                        }
                        .accessibilityLabel("Profile, \(model.displayName)")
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
