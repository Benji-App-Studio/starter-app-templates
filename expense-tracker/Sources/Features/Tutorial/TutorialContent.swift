import Foundation

/// Guides and FAQ shown on the Tutorial tab. Edit freely; every answer describes what the app does.
enum TutorialContent {
    struct Guide: Identifiable {
        var id: String { title }
        let title: String
        let colorIndex: Int
        let steps: [String]
    }

    struct Question: Identifiable {
        var id: String { question }
        let question: String
        let answer: String
    }

    struct Section: Identifiable {
        var id: String { title }
        let title: String
        let questions: [Question]
    }

    static let guides: [Guide] = [
        Guide(title: "Your first budget", colorIndex: 0, steps: [
            "On Home, tap Edit budget.",
            "Pick how long a budget lasts: a week, a month or another length.",
            "Tap Add category and give each category a spending limit.",
            "Leave “Calculate amount automatically” on to make your overall budget the sum of the limits.",
        ]),
        Guide(title: "Log a purchase", colorIndex: 5, steps: [
            "Tap the rose + on Home or Transactions.",
            "Type the amount, then choose a category.",
            "Change the date or account if you need to, and tap Save.",
        ]),
        Guide(title: "Save for a goal", colorIndex: 3, steps: [
            "Open Accounts and tap Create new account.",
            "Choose a savings type and set a savings goal.",
            "Tap Transfer balance to move money in. The bar fills as you save.",
        ]),
        Guide(title: "Pay off debt", colorIndex: 1, steps: [
            "Create a debt account such as a car loan.",
            "Enter what you owe now and the original amount.",
            "Each transfer into it pays it down, and the bar shows how much is paid off.",
        ]),
    ]

    static let sections: [Section] = [
        Section(title: "General", questions: [
            Question(question: "How do I change the budget period?",
                     answer: "Tap Edit budget on Home and choose Day, Week, Fortnightly, Month or Year. Home, Transactions and Insights then step through periods of that length."),
            Question(question: "Can my month start on payday?",
                     answer: "Yes. In Settings, set Month start day to the day you are paid."),
            Question(question: "What does Carry over do?",
                     answer: "When it is on, what you didn't spend last period is added to this period's budget, and overspending is taken off."),
            Question(question: "How do repeating transactions work?",
                     answer: "Set Repeating when you add a transaction. Each new occurrence is added on its date the next time you open the app."),
            Question(question: "What does Paid mean?",
                     answer: "Untick Paid for a bill you've logged but not paid yet. You can filter Transactions by status."),
        ]),
        Section(title: "Savings", questions: [
            Question(question: "How do I track a savings goal?",
                     answer: "Create a savings account with a goal, then use Transfer balance to move money into it."),
            Question(question: "Does net worth include savings?",
                     answer: "Net worth adds up every account: spending, savings and debt (which counts as negative)."),
        ]),
        Section(title: "Debt", questions: [
            Question(question: "How do I log a loan payment?",
                     answer: "Use Transfer balance from your spending account to the debt account. The amount owed goes down by the payment."),
            Question(question: "What is the original amount?",
                     answer: "What you first borrowed. The bar on the account shows how much of it you have paid off."),
        ]),
    ]
}
