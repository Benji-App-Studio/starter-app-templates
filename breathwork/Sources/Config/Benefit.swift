struct Benefit: Identifiable {
    var id: String { text }
    /// A glass icon from the asset catalog (`icon-moon`, `icon-wind`...).
    let icon: String
    let text: String
}
