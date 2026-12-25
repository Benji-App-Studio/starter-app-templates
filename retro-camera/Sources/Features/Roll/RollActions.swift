import Foundation

/// Saving prints out of the app. Copies only: nothing in Photos is ever changed or deleted.
enum RollActions {
    /// Returns a notice when something went wrong, nil when every print was saved.
    static func saveToPhotos(_ items: [RollItem]) async -> Notice? {
        for item in items {
            guard let data = await ImageFiles.data(RollFiles.full(item.id)) else {
                return Notice(title: "Could not save", message: "A print could not be read. Try again.")
            }
            do {
                try await PhotoLibrarySaver.save(data)
            } catch PhotoLibrarySaver.Failure.denied {
                return Notice(
                    title: "Photos access is off",
                    message: "Allow \(AppConfig.name) to add photos in Settings › Privacy › Photos."
                )
            } catch {
                return Notice(title: "Could not save", message: "Photos did not accept the print. Try again.")
            }
        }
        return nil
    }
}
