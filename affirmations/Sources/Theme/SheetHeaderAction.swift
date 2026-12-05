import Foundation

struct SheetHeaderAction {
    var title: String
    var symbol: String?
    let action: () -> Void

    static func close(_ action: @escaping () -> Void) -> SheetHeaderAction {
        SheetHeaderAction(title: "Close", symbol: "xmark", action: action)
    }
}
