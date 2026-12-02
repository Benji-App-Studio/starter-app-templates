import SwiftUI
import UIKit

extension View {
    /// Explains that notifications are off for the app and offers the iOS Settings page.
    func notificationsDeniedAlert(isPresented: Binding<Bool>) -> some View {
        modifier(NotificationsDeniedAlert(isPresented: isPresented))
    }
}

private struct NotificationsDeniedAlert: ViewModifier {
    @Binding var isPresented: Bool
    @Environment(\.openURL) private var openURL

    func body(content: Content) -> some View {
        content
            .alert("Notifications are off", isPresented: $isPresented) {
                Button("Not now", role: .cancel) {}
                Button("Open Settings", action: openSettings)
            } message: {
                Text("Allow notifications for \(AppConfig.name) in iOS Settings to get alerts.")
            }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            openURL(url)
        }
    }
}
