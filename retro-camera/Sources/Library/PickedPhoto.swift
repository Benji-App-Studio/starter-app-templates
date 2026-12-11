import PhotosUI
import SwiftUI

/// Turns a Photos picker selection into an engine source. The picker runs out of process, so no
/// library permission is needed to import.
enum PickedPhoto {
    static func source(from item: PhotosPickerItem) async -> SourceImage? {
        guard let data = try? await item.loadTransferable(type: Data.self) else { return nil }
        return SourceImage(data: data)
    }
}
