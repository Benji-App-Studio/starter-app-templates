enum FlowHeaderButton {
    case back, close, cancel

    var title: String {
        switch self {
        case .back: "Back"
        case .close: "Close"
        case .cancel: "Cancel"
        }
    }

    var symbol: String {
        switch self {
        case .back: "chevron.left"
        case .close, .cancel: "xmark"
        }
    }
}
