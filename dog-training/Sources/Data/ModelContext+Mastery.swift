import Foundation
import SwiftData

extension ModelContext {
    /// Puts a command on the mastered list, once, or takes it off with every copy an older version left.
    func setMastered(_ commandID: String, _ isMastered: Bool) {
        let records = (try? fetch(FetchDescriptor<MasteredCommand>(predicate: #Predicate { $0.commandID == commandID }))) ?? []
        if !isMastered {
            records.forEach(delete)
        } else if records.isEmpty {
            insert(MasteredCommand(commandID: commandID))
        }
        try? save()
    }
}
