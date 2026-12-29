import Foundation

/// What the pet says in the room. `{NAME}` is replaced with the pet's name.
enum RoomCopy {
    static let idle = "{NAME} NEEDS YOUR HELP TO BAKE"
    static let focusSetup = "HOW LONG SHALL WE BAKE?"
    static let breakSetup = "HOW LONG A BREAK?"
    static let focusing = "SHH... THE OVEN IS ON!"
    static let paused = "THE OVEN IS ON HOLD. TAKE YOUR TIME."
    static let extra = "GOLDEN! KEEP GOING IF YOU LIKE."
    static let finished = "A FRESH BATCH! THANK YOU!"
    static let failed = "OOPS... WE'LL BAKE AGAIN!"
    static let breakPrompt = "TIME FOR A BREAK?"
    static let breakRunning = "BREAK TIME! STRETCH AND SIP SOME WATER"
    static let decorate = "PICK A SPOT, THEN TRY SOMETHING ON!"
    static let breakOver = "BREAK'S OVER! READY TO BAKE?"
    static let lockedPlace = "OOH, WHAT COULD WE GROW OUT HERE?"
    /// What the pet says when it is tapped.
    static let taps = [
        "HEE HEE, THAT TICKLES!", "I SAVED YOU A CRUMB.", "SMELLS LIKE A GOOD DAY.",
        "FLOUR ON MY NOSE AGAIN?", "READY WHEN YOU ARE!", "ONE MORE BATCH?",
    ]
    static let strictOn = "STRICT FOCUS IS ON"
    static let strictOff = "STRICT FOCUS IS OFF"

    static func fill(_ line: String, name: String) -> String {
        line.replacingOccurrences(of: "{NAME}", with: name)
    }
}
