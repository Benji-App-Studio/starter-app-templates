import Foundation

/// What a log sheet opens on: a new entry of a kind for a profile, or an existing entry.
enum LogRoute: Identifiable {
    case new(LogKind, UUID)
    case edit(LogEntry)

    var id: String {
        switch self {
        case .new(let kind, let profile): "new.\(kind.rawValue).\(profile.uuidString)"
        case .edit(let entry): "edit.\(entry.id.uuidString)"
        }
    }

    var draft: LogDraft {
        switch self {
        case .new(let kind, let profile): LogDraft(kind: kind, profileID: profile)
        case .edit(let entry): LogDraft(entry: entry)
        }
    }
}
