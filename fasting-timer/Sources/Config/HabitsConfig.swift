import Foundation

/// The healthy habits on Today. Checked per day; edit the list freely.
enum HabitsConfig {
    static let habits: [Benefit] = [
        Benefit(symbol: "figure.walk", text: "A short walk after a meal"),
        Benefit(symbol: "cup.and.saucer", text: "No sugary drinks today"),
        Benefit(symbol: "bed.double", text: "In bed before 11 PM"),
        Benefit(symbol: "carrot", text: "Vegetables with two meals"),
    ]
}
