import Foundation

enum FlowHeaderButton {
    case back, close, cancel

    var title: String {
        switch self {
        case .back: "Back"
        case .close: "Close"
        case .cancel: "Cancel"
        }
    }
}
