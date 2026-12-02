import SwiftUI

/// The app's page in the Settings app, where notifications are turned back on.
enum SystemSettings {
    static var url: URL? { URL(string: UIApplication.openSettingsURLString) }
}
