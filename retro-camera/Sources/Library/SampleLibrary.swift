import UIKit

/// Our own sample photos (Sume), bundled as data assets. Used by onboarding, the paywall's
/// before and after, the Films tab and the debug sample data.
enum SampleLibrary {
    static let names = ["sample-car", "sample-tram", "sample-window", "sample-seaside",
                        "sample-rooftop", "sample-dog", "sample-flowers", "sample-beach"]

    static func data(_ name: String) -> Data? {
        NSDataAsset(name: name)?.data
    }

    static func source(_ name: String) -> SourceImage? {
        data(name).flatMap(SourceImage.init(data:))
    }

    /// A sample for a film card, picked so neighbouring cards differ.
    static func name(for index: Int) -> String {
        names[index % names.count]
    }
}
