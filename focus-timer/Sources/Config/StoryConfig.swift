import Foundation

/// The opening story, step by step. No quiz: the pet introduces itself, asks for a name, explains
/// the deal and bakes a first batch with you. Rewrite the lines for your own character; keep each
/// one short.
enum StoryConfig {
    static let defaultName = "PIP"
    static let nameLimit = 12
    static let welcomeTitle = AppConfig.name.uppercased()
    static let welcomeSubtitle = "A FOCUS TIMER WITH A FRIEND"
    static let welcomeButton = "MEET YOUR BAKER"
    static let nameLabel = "NAME:"

    static let beats: [StoryBeat] = [
        StoryBeat(id: 1, pose: .wave, line: "OH! YOU SPOTTED ME", button: "HI THERE!"),
        StoryBeat(
            id: 2, pose: .think, asks: .name,
            line: "HMM... WHAT'S MY NAME?",
            note: "(YOU CAN RENAME ME ANY TIME)",
            button: "YOUR NAME IS..."
        ),
        StoryBeat(id: 3, pose: .star, line: "{NAME}? I LOVE IT! I FELL OFF A SHOOTING STAR, RIGHT INTO YOUR PHONE", button: "A STAR?"),
        StoryBeat(id: 4, pose: .baking, line: "YES! AND NOW IT'S MY BAKERY. MY COOKIES ARE FAMOUS IN HERE", button: "THEY SMELL GREAT!"),
        StoryBeat(id: 5, pose: .sad, line: "BUT EVERY TIME YOU PICK UP YOUR PHONE, I LOOK UP AND FORGET THE OVEN...", button: "OH NO!"),
        StoryBeat(id: 6, pose: .burnt, line: "AND THE WHOLE BATCH BURNS", button: "I'LL HELP YOU!", sound: .burnt),
        StoryBeat(id: 7, pose: .idle, asks: .bake, line: "HOORAY! STAY WITH ME WHILE I BAKE. SHALL WE TRY ONE?", button: "HOLD TO BAKE"),
        StoryBeat(id: 8, pose: .cookie, line: "OUR FIRST COOKIE! THE LONGER YOU FOCUS, THE MORE I CAN BAKE", button: "WHAT ARE THEY FOR?", sound: .done),
        StoryBeat(id: 9, pose: .happy, showsRoom: true, line: "COOKIES BUY THINGS FOR MY ROOM! SHALL WE GET STARTED, YOU AND ME?", button: "LET'S FOCUS!"),
    ]

    /// The pet's words while the first batch is in the oven, and after letting go too early.
    static let bakingLine = "SHHH... IT'S IN THE OVEN"
    static let letGoLine = "SO CLOSE! HOLD ON A LITTLE LONGER"
}
