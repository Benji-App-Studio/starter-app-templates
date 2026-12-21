import Foundation

/// The tab bar: Today, Calendar, the centre +, Self Care and Mine.
/// `log` never stays selected; choosing it opens the day editor.
enum AppTab: Hashable {
    case today, calendar, log, selfCare, mine
}
