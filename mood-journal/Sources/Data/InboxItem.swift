import Foundation
import SwiftData

/// A note in the in-app Notifications list, written by the app itself when something worth
/// remembering happens (a streak milestone, a finished test, a reminder set).
@Model
final class InboxItem {
    var date: Date = Date.now
    var title: String = ""
    var body: String = ""
    var symbol: String = "bell"

    init(date: Date = .now, title: String, body: String, symbol: String) {
        self.date = date
        self.title = title
        self.body = body
        self.symbol = symbol
    }
}
