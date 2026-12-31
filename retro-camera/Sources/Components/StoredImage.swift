import SwiftUI

/// A print or thumbnail from the app's own files, loaded off the main actor.
struct StoredImage: View {
    private let url: URL
    private let contentMode: ContentMode
    private let version: Data?
    private let develops: Bool
    private let onDeveloped: () -> Void

    @State private var image: UIImage?
    @State private var development = 1.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// - Parameters:
    ///   - version: changes when the file is rewritten at the same URL (a re-edited print), to load it again.
    ///   - develops: a new print, which comes up on blank paper once; `onDeveloped` says it has started.
    init(url: URL, contentMode: ContentMode = .fill, version: Data?, develops: Bool = false,
         onDeveloped: @escaping () -> Void = {}) {
        self.url = url
        self.contentMode = contentMode
        self.version = version
        self.develops = develops
        self.onDeveloped = onDeveloped
        // Seen before: right from the first frame.
        let seen = develops ? nil : ImageFiles.thumbnails.object(forKey: Self.key(url, version))
        _image = State(initialValue: seen)
    }

    var body: some View {
        ZStack {
            // A fitted print sits on whatever is behind it, so only a filled tile gets a placeholder.
            if contentMode == .fill { Theme.raised }
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
                    .modifier(Developing(progress: development))
                    .transition(.opacity)
            }
        }
        .animation(develops ? nil : Motion.appear, value: image == nil)
        .task(id: LoadKey(url: url, version: version)) { await load() }
    }

    private func load() async {
        let key = Self.key(url, version)
        if contentMode == .fill, let seen = ImageFiles.thumbnails.object(forKey: key), !develops {
            image = seen
            return
        }
        guard let loaded = await ImageFiles.load(url), !Task.isCancelled else { return }
        if contentMode == .fill { ImageFiles.thumbnails.setObject(loaded, forKey: key) }
        if develops { development = 0 }
        image = loaded
        if develops {
            // The editor or the collage maker is still closing over the roll.
            try? await Task.sleep(for: Motion.betweenSheets)
            withAnimation(Motion.reduced(Motion.develop, reduceMotion: reduceMotion)) { development = 1 }
            onDeveloped()
        }
    }

    private static func key(_ url: URL, _ version: Data?) -> NSString {
        "\(url.lastPathComponent) \(version?.hashValue ?? 0)" as NSString
    }

    private struct LoadKey: Equatable {
        let url: URL
        let version: Data?
    }
}
