import Foundation

enum QuizLibrary {
    static let questions: [QuizQuestion] = [
        QuizQuestion(prompt: "Which muscle should you squeeze?",
                     options: ["Your buttocks", "The muscle that stops urine flow", "Your stomach"],
                     correct: 1, explanation: "It's the lift you'd use to stop urine or hold in gas. Glutes and belly stay relaxed."),
        QuizQuestion(prompt: "What should you do with your breath during a hold?",
                     options: ["Hold it", "Keep breathing normally", "Breathe as fast as you can"],
                     correct: 1, explanation: "Holding your breath pushes down on the pelvic floor. Breathe through every hold."),
        QuizQuestion(prompt: "Why does every squeeze have a relax phase?",
                     options: ["To save time", "Letting go fully is part of the exercise", "It doesn't matter"],
                     correct: 1, explanation: "A muscle that never relaxes gets tired and tight. The release is half the work."),
        QuizQuestion(prompt: "How often should you train?",
                     options: ["Once a week, very hard", "A few short sessions most days", "Only when you remember"],
                     correct: 1, explanation: "Short, regular sessions over weeks are what builds strength."),
    ]
}
