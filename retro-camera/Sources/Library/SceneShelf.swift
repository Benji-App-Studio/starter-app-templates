import Foundation

/// Every photo the app ships, tall scenes first, for cards that need a picture: films, mixes.
enum SceneShelf {
    static let names = ["scene-coast", "scene-window", "scene-bike", "scene-party", "scene-picnic", "scene-rooftop"]
        + SampleLibrary.names

    static func name(for index: Int) -> String {
        names[index % names.count]
    }
}
