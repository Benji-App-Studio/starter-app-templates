import Foundation

/// Builds the mailto links for feedback, feature requests and test reports. These open the Mail
/// app with the text filled in; nothing is sent from inside the app.
enum MailLink {
    static func make(subject: String, body: String = "") -> URL? {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = AppConfig.supportEmail
        components.queryItems = [URLQueryItem(name: "subject", value: subject), URLQueryItem(name: "body", value: body)]
        return components.url
    }

    static let unavailable = Notice(
        title: "Mail isn't set up",
        message: "Add a mail account in the Mail app, or write to \(AppConfig.supportEmail) from any email app."
    )
}
