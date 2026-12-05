import Foundation

/// The tab bar, as in the reference: Today, Calendar, the centre +, Self Care and Mine.
/// `log` never stays selected; choosing it opens the day editor.
enum AppTab: Hashable {
    case today, calendar, log, selfCare, mine
}
