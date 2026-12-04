import Foundation

extension Formats {
    /// A rest length the way the exercise card's chip says it: "45s", "1m 30s", "2m".
    static func rest(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let rest = seconds % 60
        guard minutes > 0 else { return "\(rest)s" }
        return rest == 0 ? "\(minutes)m" : "\(minutes)m \(rest)s"
    }
}
