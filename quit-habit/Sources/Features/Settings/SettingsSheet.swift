import SwiftUI

/// Settings as a full-screen sheet with Close.
struct SettingsSheet: View {
    @Environment(Router.self) private var router

    var body: some View {
        SettingsView(onClose: router.close)
    }
}
