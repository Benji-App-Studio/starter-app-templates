import Foundation

/// Everything that turns an original photo into the finished print. Saved with each photo (so it can
/// be edited again) and as the body of a mix.
nonisolated struct EditRecipe: Codable, Sendable, Hashable {
    var presetID: String
    /// How much of the film to apply, 0...1.
    var intensity: Double = 1
    var adjust = Adjustments()
    var light: LightOverlay = .none
    var lightAmount: Double = 0.6
    var frame: PhotoFrame = .none
    var crop: CropRatio = .original

    static let original = EditRecipe(presetID: FilmCatalog.original.id)

    init(
        presetID: String,
        intensity: Double = 1,
        adjust: Adjustments = Adjustments(),
        light: LightOverlay = .none,
        lightAmount: Double = 0.6,
        frame: PhotoFrame = .none,
        crop: CropRatio = .original
    ) {
        self.presetID = presetID
        self.intensity = intensity
        self.adjust = adjust
        self.light = light
        self.lightAmount = lightAmount
        self.frame = frame
        self.crop = crop
    }

    var preset: FilmPreset { FilmCatalog.preset(presetID) }

    /// True when saving this needs Pro: a pro film, overlay or frame.
    var needsPro: Bool { preset.isPro || light.isPro || frame.isPro }

    func encoded() -> Data { (try? JSONEncoder().encode(self)) ?? Data() }

    static func decode(_ data: Data?) -> EditRecipe? {
        guard let data else { return nil }
        return try? JSONDecoder().decode(EditRecipe.self, from: data)
    }
}
