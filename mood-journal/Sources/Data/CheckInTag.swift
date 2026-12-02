import Foundation
import SwiftData

/// What a day was about, one row per picked tag (the RN app's `check_in_tags` table).
@Model
final class CheckInTag {
    /// Stored as-is; renaming a tag in `JournalConfig` splits its history in Trends.
    var label: String
    var checkIn: CheckIn?

    init(label: String) {
        self.label = label
    }
}
