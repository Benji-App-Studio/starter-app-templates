import SwiftData
import SwiftUI

/// Everything that is not logged many times a day: routines, firsts, growth, milestones and health for a
/// baby; health, journal and routines for the parent. Reads its own entries, however old they are.
struct KeepsakeRows: View {
    private static let kinds: [LogKind] = [.routine, .first, .growth, .milestone, .medical, .vaccine, .parentHealth, .journal, .parentRoutine]

    let profile: Profile
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Query private var entries: [LogEntry]

    init(profile: Profile) {
        self.profile = profile
        let id = profile.id, raws = Self.kinds.map(\.rawValue)
        _entries = Query(filter: #Predicate { $0.profileID == id && raws.contains($0.kindRaw) }, sort: \.start, order: .reverse)
    }

    private var shown: [LogKind] {
        let own = profile.isParent ? TrackedActivity.parent : TrackedActivity.baby
        return Self.kinds.filter { kind in own.contains { $0.kind == kind && model.isOn($0) } }
    }

    var body: some View {
        if !shown.isEmpty {
            ListSection(title: profile.isParent ? "For you" : "Keepsakes and care") {
                ForEach(shown) { row($0) }
            }
        }
    }

    @ViewBuilder
    private func row(_ kind: LogKind) -> some View {
        let own = entries.filter { $0.kind == kind }
        switch kind {
        case .growth:
            KeepsakeRow(kind: kind, title: "Growth", detail: latest(own, or: "Weight, height and head size"),
                        value: own.first { $0.weightKg != nil }?.weightKg.map(model.units.body.formatWeight)) {
                navigator.path.append(.growth(.weight))
            }
        case .milestone:
            KeepsakeRow(kind: kind, title: "Milestones", detail: own.first.map(EntrySummary.title) ?? "From the first smile to the first steps",
                        value: own.isEmpty ? nil : "\(own.count) reached") { navigator.path.append(.milestones) }
        case .medical:
            KeepsakeRow(kind: kind, title: "Medical", detail: latest(own, or: "Temperature and medicine")) { navigator.path.append(.health(.medical)) }
        case .vaccine:
            KeepsakeRow(kind: kind, title: "Vaccines", detail: latest(own, or: "What was given, and when")) { navigator.path.append(.health(.vaccine)) }
        default:
            KeepsakeRow(kind: kind, title: title(kind), detail: latest(own, or: invitation(kind)), adds: true) {
                navigator.log(kind, for: profile.id, model: model)
            }
        }
    }

    private func latest(_ own: [LogEntry], or invitation: String) -> String {
        guard let entry = own.first else { return invitation }
        let day = entry.kind.isAllDay ? Format.day(entry.start) : Format.dayTime(entry.start)
        return entry.kind == .growth || entry.kind == .medical || entry.kind == .vaccine ? day : "\(EntrySummary.title(entry)) · \(day)"
    }

    private func title(_ kind: LogKind) -> String {
        switch kind {
        case .routine, .parentRoutine: "Routines"
        case .first: "Firsts"
        case .parentHealth: "Your health"
        default: kind.title
        }
    }

    private func invitation(_ kind: LogKind) -> String {
        switch kind {
        case .routine: "Bath, tummy time and more"
        case .first: "A first laugh, word or step"
        case .journal: "A few lines about today"
        case .parentRoutine: "A walk, a stretch, a shower"
        default: "How your body feels"
        }
    }
}
