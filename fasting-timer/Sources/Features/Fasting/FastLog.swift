import Foundation
import Observation
import SwiftData

/// The only place that starts, ends, changes or deletes a fast. Every write is saved at once; when the store refuses,
/// the screen goes back to what is saved and `failure` says so.
@Observable
final class FastLog {
    /// A fast that was just deleted, until `forgetDeleted` or the next one.
    private(set) var deleted: DeletedFast?
    var failure: Notice?

    /// Lights a candle. Nil when one burns already, or when the store refused.
    @discardableResult
    func light(_ plan: FastingProtocol, at start: Date = .now, context: ModelContext) -> Fast? {
        guard Self.running(in: context) == nil else { return nil }
        let fast = Fast(protocolID: plan.id, goalHours: plan.fastHours, startedAt: start)
        context.insert(fast)
        return save(context) ? fast : nil
    }

    @discardableResult
    func blowOut(_ fast: Fast, at end: Date = .now, context: ModelContext) -> Bool {
        fast.endedAt = max(end, fast.startedAt.addingTimeInterval(1))
        return save(context)
    }

    /// Takes back a `blowOut`. Not when another candle burns by now.
    @discardableResult
    func relight(_ fast: Fast, context: ModelContext) -> Bool {
        guard Self.running(in: context) == nil else { return false }
        fast.endedAt = nil
        fast.mood = nil
        return save(context)
    }

    /// Cuts the burning candle to another length.
    func cut(_ fast: Fast, to plan: FastingProtocol, context: ModelContext) {
        fast.protocolID = plan.id
        fast.goalHours = plan.fastHours
        save(context)
    }

    func rate(_ fast: Fast, mood: Int?, context: ModelContext) {
        fast.mood = mood
        save(context)
    }

    /// Writes a draft into `fast`, or into a new one.
    @discardableResult
    func write(_ draft: FastDraft, into fast: Fast?, context: ModelContext) -> Bool {
        let plan = FastingProtocol.with(id: draft.protocolID)
        let target = fast ?? Fast(protocolID: plan.id, goalHours: plan.fastHours, startedAt: draft.startedAt)
        if fast == nil { context.insert(target) }
        target.protocolID = plan.id
        target.goalHours = plan.fastHours
        target.startedAt = draft.startedAt
        target.endedAt = draft.endedAt
        target.mood = draft.mood
        return save(context)
    }

    @discardableResult
    func delete(_ fast: Fast, context: ModelContext) -> Bool {
        let copy = DeletedFast(fast)
        context.delete(fast)
        guard save(context) else { return false }
        deleted = copy
        return true
    }

    /// Undo for a delete. A burning one comes back only when no other candle burns.
    func restore(context: ModelContext) {
        guard let copy = deleted else { return }
        deleted = nil
        if copy.endedAt == nil, Self.running(in: context) != nil { return }
        context.insert(copy.restored())
        save(context)
    }

    func forgetDeleted() { deleted = nil }

    static func running(in context: ModelContext) -> Fast? {
        var request = FetchDescriptor<Fast>(predicate: #Predicate { $0.endedAt == nil }, sortBy: [SortDescriptor(\.startedAt, order: .reverse)])
        request.fetchLimit = 1
        return try? context.fetch(request).first
    }

    @discardableResult
    private func save(_ context: ModelContext) -> Bool {
        do {
            try context.save()
            return true
        } catch {
            context.rollback()
            failure = Notice(title: "Not saved", message: "The phone could not save this. Make some room on it and try again.")
            return false
        }
    }
}
