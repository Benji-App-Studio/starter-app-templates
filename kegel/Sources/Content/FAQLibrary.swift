import Foundation

/// Short answers to the questions men ask most. Replaces the reference app's live "Ask" chat.
enum FAQLibrary {
    static let all: [FAQItem] = [
        FAQItem(question: "How long until I notice anything?",
                answer: "It varies. Most training programs that have been studied run for six to twelve weeks of regular practice. Stay consistent and judge it after a couple of months, not a couple of days."),
        FAQItem(question: "Can I do Kegels anywhere?",
                answer: "Yes. Once you know the muscle, nobody can tell you are doing them. Start lying down or sitting, then try standing once it feels easy."),
        FAQItem(question: "My muscles feel tired or sore. Is that normal?",
                answer: "A little fatigue early on is common. Pain is not. Take a rest day, focus on full relaxation between squeezes and see a doctor if pain continues."),
        FAQItem(question: "Do I need all three sessions every day?",
                answer: "Two sessions is a good daily target. The third is optional for days you have the time."),
        FAQItem(question: "Is this a treatment for erectile dysfunction?",
                answer: "No. Holdfast is a training app, not a medical treatment. Erection problems can be a sign of other health issues, so talk to a doctor about them."),
        FAQItem(question: "Does any of my data leave my phone?",
                answer: "No. Your answers, sessions and progress stay on this device. There is no account and nothing is uploaded."),
    ]
}
