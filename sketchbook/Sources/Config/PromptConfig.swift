import Foundation

/// One small thing to draw each day. The list repeats; the day of the year picks the prompt.
enum PromptConfig {
    static let prompts: [String] = [
        "Draw the mug you drink from most",
        "Your shoes, from above",
        "A plant on your windowsill",
        "Three keys from your keyring",
        "The view from where you are sitting",
        "A fruit cut in half",
        "Your hand holding a pencil",
        "A chair, in one continuous line",
        "Something blue in this room",
        "A map of your morning",
        "Clouds, in five minutes",
        "A leaf, as big as the page",
        "Your favourite snack, with its wrapper",
        "A doorway you walk through every day",
        "Five circles that turn into five things",
        "A pet, real or imagined",
        "The inside of your bag",
        "A tree, using only dots",
        "A building on your street",
        "Something that makes a sound",
        "A teapot or kettle",
        "Your favourite word, in letters you invent",
        "A shell, a stone or a pinecone",
        "Light falling across a wall",
        "A pattern from your clothes",
        "Breakfast, from above",
        "A bicycle, wheels first",
        "Something you would like to own",
        "A face made of fruit",
        "Tonight's sky",
        "A self-portrait without looking at the page",
    ]

    static func prompt(for date: Date = .now) -> String {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
        return prompts[(day - 1) % prompts.count]
    }
}
