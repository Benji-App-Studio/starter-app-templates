/// One line on the paywall about what is inside.
struct PaywallFeature: Identifiable {
    var id: String { title }
    let symbol: String
    let title: String
    let text: String
}
