import Foundation

/// The two "To know you better" questions. Answers stay on the phone; no community numbers.
struct HomeQuestion: Identifiable {
    let id: String
    let text: String
    let options: [String]

    static let all = [
        HomeQuestion(id: "warningSigns", text: "Do you notice warning signs before an attack?",
                     options: ["No", "Yes", "Not sure"]),
        HomeQuestion(id: "headacheDays", text: "About how many headache days did you have last month?",
                     options: ["0–3", "4–7", "8–14", "15+"]),
    ]
}
