import Foundation

struct Price: Codable, Hashable, Sendable {
    let amount: Int
    let currency: Currency

    static func cookies(_ amount: Int) -> Price { Price(amount: amount, currency: .cookies) }
    static func pies(_ amount: Int) -> Price { Price(amount: amount, currency: .pies) }
}
