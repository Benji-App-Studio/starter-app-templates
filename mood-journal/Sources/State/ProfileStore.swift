import Foundation
import Observation

/// The profile photo, kept as a file in Documents so UserDefaults stays small.
@Observable
final class ProfileStore {
    private(set) var photo: Data?

    private let url = URL.documentsDirectory.appending(path: "profile-photo.jpg")

    init() {
        photo = try? Data(contentsOf: url)
    }

    func setPhoto(_ data: Data?) {
        photo = data
        if let data {
            try? data.write(to: url, options: .atomic)
        } else {
            try? FileManager.default.removeItem(at: url)
        }
    }
}
