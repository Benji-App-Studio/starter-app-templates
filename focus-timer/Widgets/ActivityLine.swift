import Foundation

extension FocusActivityAttributes.ContentState {
    /// What the pet is up to, in a few words.
    func line(name: String, isDone: Bool) -> String {
        if isBreak { return isDone ? "BREAK'S OVER!" : "BREAK TIME" }
        if heldAt != nil { return "THE OVEN IS ON HOLD" }
        if isDone { return keepsBaking ? "GOLDEN! STILL BAKING" : "A FRESH BATCH IS READY!" }
        return "\(name) IS BAKING"
    }
}
