struct Award: Identifiable, Hashable {
    let id: String
    let title: String
    let detail: String
    let symbol: String
    let tier: AwardTier
    let rule: AwardRule
}
