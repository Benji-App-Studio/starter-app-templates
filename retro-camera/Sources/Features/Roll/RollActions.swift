import Foundation

/// Saving prints out of the app. Copies only: nothing in Photos is ever changed or deleted.
enum RollActions {
    /// Stops at the first problem and says how many prints were saved before it.
    static func saveToPhotos(_ items: [RollItem]) async -> SaveResult {
        for (saved, item) in items.enumerated() {
            guard let data = await ImageFiles.data(RollFiles.full(item.id)) else {
                return SaveResult(saved: saved, problem: problem("A print could not be read.", saved: saved, of: items.count))
            }
            do {
                try await PhotoLibrarySaver.save(data)
            } catch PhotoLibrarySaver.Failure.denied {
                return SaveResult(saved: saved, problem: Notice(
                    title: "Photos access is off",
                    message: "Allow \(AppConfig.name) to add photos in Settings › Privacy & Security › Photos."
                ))
            } catch {
                return SaveResult(saved: saved, problem: problem("Photos did not accept a print.", saved: saved, of: items.count))
            }
        }
        return SaveResult(saved: items.count, problem: nil)
    }

    private static func problem(_ reason: String, saved: Int, of count: Int) -> Notice {
        saved == 0
            ? Notice(title: "Could not save", message: "\(reason) Try again.")
            : Notice(title: "Saved \(saved) of \(count)", message: "\(reason) Try the others again.")
    }
}
