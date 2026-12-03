import Foundation

/// What the pet bakes while you focus. Cookies come with every session; pies only with Pro.
enum Currency: String, Codable, Sendable {
    case cookies, pies

    var icon: String {
        switch self {
        case .cookies: "icon-cookie"
        case .pies: "icon-pie"
        }
    }

    var name: String {
        switch self {
        case .cookies: "COOKIES"
        case .pies: "PIES"
        }
    }
}
