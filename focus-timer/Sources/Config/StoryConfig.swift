import Foundation

/// The opening story, beat by beat. No quiz: the pet introduces itself, asks for a name and
/// explains the deal. Rewrite the lines for your own character; keep each one short.
enum StoryConfig {
    static let defaultName = "PIP"
    static let nameLimit = 12
    static let welcomeTitle = AppConfig.name.uppercased()
    static let welcomeSubtitle = "A FOCUS TIMER WITH A FRIEND"
    static let welcomeButton = "MEET YOUR BAKER"
    static let nameLabel = "NAME:"

    static let beats: [StoryBeat] = [
        StoryBeat(id: 1, pose: .wave, lines: [], button: "HI THERE!"),
        StoryBeat(
            id: 2, pose: .think,
            lines: ["OH! YOU SPOTTED ME", "HMM... WHAT'S MY NAME?"],
            note: "(YOU CAN RENAME ME ANY TIME. I'M STILL WORKING OUT WHO I WANT TO BE...)",
            asksName: true, button: "YOUR NAME IS..."
        ),
        StoryBeat(id: 3, pose: .happy, lines: ["{NAME}?... I LOVE IT!"], button: "WHERE DID YOU COME FROM?"),
        StoryBeat(id: 4, pose: .star, lines: ["A SHOOTING STAR CRUMBLED RIGHT OVER YOUR TOAST ONE MORNING"], button: "A STAR?"),
        StoryBeat(id: 5, pose: .cookie, lines: ["ONE WARM CRUMB ROLLED INTO YOUR PHONE. NOW THIS IS MY BAKERY"], button: "NEXT"),
        StoryBeat(id: 6, pose: .phone, lines: ["TRUTH IS, A PHONE IS A VERY NOISY PLACE TO LIVE"], button: "TOO NOISY FOR WHAT?"),
        StoryBeat(id: 7, pose: .baking, lines: ["BAKING!", "MY COOKIES ARE FAMOUS IN HERE."], button: "NEXT"),
        StoryBeat(id: 8, pose: .sad, lines: ["BUT EVERY TIME YOU PICK UP YOUR PHONE, I LOOK UP AND FORGET THE OVEN."], button: "NEXT"),
        StoryBeat(id: 9, pose: .burnt, lines: ["AND THE WHOLE BATCH... BURNS"], button: "I'LL HELP YOU!"),
        StoryBeat(
            id: 10, pose: .happy,
            lines: ["YOU'LL HELP? HOORAY!", "WHEN YOU PUT YOUR PHONE DOWN TO FOCUS, I CAN WATCH MY OVEN"],
            button: "NEXT"
        ),
        StoryBeat(id: 11, pose: .cookie, art: .treats, lines: ["THE LONGER YOU FOCUS, THE MORE I CAN BAKE!"], button: "NEXT"),
        StoryBeat(id: 12, pose: .idle, art: .room, lines: ["WE CAN SWAP WHAT I BAKE FOR THINGS TO FURNISH MY ROOM!"], button: "NEXT"),
        StoryBeat(
            id: 13, pose: .mug, art: .room,
            lines: ["WITH \(AppConfig.name.uppercased()) PRO I CAN BAKE PIES TOO.", "PIES BUY THE FANCIEST FURNITURE!"],
            button: "NEXT"
        ),
        StoryBeat(id: 14, pose: .wave, art: .room, lines: ["SHALL WE GET STARTED, YOU AND ME?"], button: "LET'S FOCUS!"),
    ]
}
