import Foundation

/// The guides and questions of the help page. Edit them freely; every answer says what the app does.
enum HelpContent {
    struct Guide: Identifiable {
        let title: String
        let colorIndex: Int
        let steps: [String]
        var id: String { title }
    }

    struct Question: Identifiable {
        let question: String
        let answer: String
        var id: String { question }
    }

    static let guides: [Guide] = [
        Guide(title: "Fill envelopes", colorIndex: 0, steps: [
            "On Envelopes, tap Change the envelopes.",
            "Tap Add an envelope and choose a category.",
            "Tap + and − to put money in or take it out. You can also type the amount.",
        ]),
        Guide(title: "Write an entry", colorIndex: 5, steps: [
            "Tap the + at the bottom.",
            "Type the amount and choose the envelope. It shows what will be left.",
            "Tap Save.",
        ]),
        Guide(title: "Move money", colorIndex: 4, steps: [
            "Touch and hold an envelope, or open it, and choose Move money.",
            "Choose the two envelopes and type the amount.",
            "It counts only for this time. The budgets stay as they are.",
        ]),
        Guide(title: "Save for a goal", colorIndex: 3, steps: [
            "On Accounts, tap + and choose Savings.",
            "Type the goal and save.",
            "Use Move money between accounts to put money in. At the goal the envelope is sealed.",
        ]),
    ]

    static let questions: [Question] = [
        Question(question: "Can my month start on payday?",
                 answer: "Yes. In Settings, set First day of the month. Home, Activity and Insights follow it."),
        Question(question: "What happens with money that is left?",
                 answer: "Every envelope is filled again, and you can put what was left into a savings account. With Carry over on, it stays in the envelopes, and what you spent too much is taken off."),
        Question(question: "What is a fixed sum?",
                 answer: "The money you have for the time. You fill the envelopes from it and see what is not in one yet. Without it, your budget is what the envelopes hold together."),
        Question(question: "How do entries repeat?",
                 answer: "Choose Repeats when you write an entry. The next one is written on its day, the first time you open the app on or after it."),
        Question(question: "What does Not paid mean?",
                 answer: "You wrote down a bill but did not pay it yet. It counts as spent. Tap the ring when you have paid it."),
        Question(question: "How do I write down a loan payment?",
                 answer: "Move money from your account to the debt account. What you owe goes down by that amount."),
        Question(question: "Where is my data?",
                 answer: "On this iPhone. Delete all data in Settings removes it."),
    ]
}
