import Foundation

/// What the log sheet is showing.
enum LogMode: Equatable {
    /// The search field and the built-in food list.
    case search
    /// One food from the list, with a servings stepper.
    case food(Food)
    /// Name, calories and grams typed by hand.
    case manual
}
