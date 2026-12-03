import SwiftUI

/// Opens a mail draft to support; with no mail account, says where to write instead.
enum Support {
    static func contact(openURL: OpenURLAction, failed: @escaping (Notice) -> Void) {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let noMail = Notice(title: "No mail app set up", message: "Write to \(AppConfig.supportEmail) from any email app.")
        guard let url = URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)") else {
            failed(noMail)
            return
        }
        openURL(url) { accepted in
            if !accepted { failed(noMail) }
        }
    }
}
