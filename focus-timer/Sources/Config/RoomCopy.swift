import Foundation

/// What the pet says in the room. `{NAME}` is replaced with the pet's name.
enum RoomCopy {
    static let idle = "{NAME} NEEDS YOUR HELP TO BAKE"
    static let focusSetup = "HOW LONG SHALL WE BAKE?"
    static let breakSetup = "HOW LONG A BREAK?"
    static let focusing = "SHH... THE OVEN IS ON!"
    static let finished = "A FRESH BATCH! THANK YOU!"
    static let failed = "OOPS... WE'LL BAKE AGAIN!"
    static let breakPrompt = "TIME FOR A BREAK?"
    static let breakRunning = "BREAK TIME! STRETCH AND SIP SOME WATER"
    static let decorate = "TAP A + TO FURNISH {NAME}'S ROOM!"
    static let strictOn = "STRICT FOCUS IS ON"
    static let strictOff = "STRICT FOCUS IS OFF"

    static func fill(_ line: String, name: String) -> String {
        line.replacingOccurrences(of: "{NAME}", with: name)
    }
}
