import Foundation

/// The quick picks for a start or end time.
enum TimeChoice: Hashable {
    case now, hourAgo, other, ongoing
}
