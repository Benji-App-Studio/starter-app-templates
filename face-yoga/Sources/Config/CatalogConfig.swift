import Foundation

/// Everything the Exercise tab offers below the personal programme: target areas, courses, gua
/// sha, popular programmes and activities. All of it is bundled and written here.
enum CatalogConfig {
    // MARK: Target areas (one course per area, free)

    static let targetAreas: [Course] = FaceArea.allCases.map { areaCourse($0) }

    private static func areaCourse(_ area: FaceArea) -> Course {
        let own = ExerciseLibrary.all.filter { $0.areas.first == area && !$0.id.hasPrefix("gua") }.map(\.id)
        let shared = ExerciseLibrary.all.filter { $0.areas.contains(area) && $0.areas.first != area && !$0.id.hasPrefix("gua") }.map(\.id)
        let core = own + shared
        return Course(
            id: "area-\(area.rawValue)",
            title: area.title,
            about: "Short lessons that stay on the \(area.title.lowercased()) area. Start with the warm-up, then add the second lesson when the first feels easy.",
            benefits: ["Works the \(area.title.lowercased()) area on purpose", "Short enough for any day", "Pairs with your daily programme"],
            lessons: [
                Workout(id: "area-\(area.rawValue)-1", title: "\(area.title) Warm-up",
                        about: "The basic moves for this area, played slowly.", benefits: [],
                        exerciseIDs: ["palm-glide"] + core, tint: area.tint),
                Workout(id: "area-\(area.rawValue)-2", title: "\(area.title) Deep Work",
                        about: "The same moves again with a calm finish.", benefits: [],
                        exerciseIDs: core + core.prefix(1) + ["temple-circles"], tint: area.tint),
            ],
            art: area.art, tint: area.tint)
    }

    // MARK: Mira's courses (PRO)

    static let signature: [Course] = [
        Course(id: "four-lifts", title: "Four Lift Routines",
               about: "Mira's four favourite lifting sets, one for each zone of the face. Do one a day or all four in a row.",
               benefits: ["A lift for every zone", "Builds a steady habit", "No tools needed"],
               lessons: [
                   lesson("four-lifts-1", "Forehead Lift", ["temple-circles", "forehead-sweep", "brow-lift", "bridge-slide", "forehead-sweep"], .butter),
                   lesson("four-lifts-2", "Eye Lift", ["feather-tap", "eye-frame", "brow-lift", "temple-circles"], .sky),
                   lesson("four-lifts-3", "Cheek Lift", ["palm-glide", "apple-lift", "cheek-balloon", "smile-press"], .blush),
                   lesson("four-lifts-4", "Chin Lift", ["neck-stretch", "jaw-sweep", "sky-kiss", "kiss-hold"], .sage),
               ], art: Art.miraWelcome, tint: .peach, isPro: true),
        Course(id: "morning-reset", title: "Five-Minute Morning Reset",
               about: "Three quick sets to shake off sleep: move fluid, open the eyes, wake the cheeks.",
               benefits: ["Settles a puffy morning face", "Done before the kettle boils", "Gentle enough for every day"],
               lessons: [
                   lesson("morning-1", "Wake", ["palm-glide", "feather-tap", "temple-circles"], .butter),
                   lesson("morning-2", "Open", ["brow-lift", "eye-frame", "bridge-slide"], .sky),
                   lesson("morning-3", "Lift", ["apple-lift", "jaw-sweep", "sky-kiss"], .peach),
               ], art: Art.miraHug, tint: .butter, isPro: true),
    ]

    // MARK: Gua sha

    static let guaShaCourse = Course(
        id: "gua-sha-full", title: "Full Face Gua Sha",
        about: "Three short routines with a gua sha stone. Read the introduction first, use a face oil, and keep the pressure light.",
        benefits: ["Relaxes the jaw and neck", "Helps puffiness go down", "A calm evening ritual"],
        lessons: [
            lesson("gua-1", "Jaw and Chin", ["gua-jaw", "gua-neck"], .sage),
            lesson("gua-2", "Cheeks", ["gua-cheek", "gua-jaw"], .blush),
            lesson("gua-3", "Neck Finish", ["gua-neck", "neck-stretch"], .sky),
        ], art: Art.miraGuaSha, tint: .butter, isPro: true)

    // MARK: Most popular programmes (PRO)

    static let popular: [Course] = [
        Course(id: "jawline-shaper", title: "Super Jawline Shaper",
               about: "A clear jawline changes the whole face. Three lessons for the chin, the jaw and the neck under them.",
               benefits: ["Defines the jawline", "Lengthens the neck", "Works the area under the chin"],
               lessons: [
                   lesson("jaw-1", "Wake the Jaw", ["neck-stretch", "jaw-sweep", "kiss-hold", "jaw-sweep"], .sage),
                   lesson("jaw-2", "Jaw Shaper", ["jaw-sweep", "sky-kiss", "smile-press", "jaw-sweep"], .sage),
                   lesson("jaw-3", "Lower Face Finish", ["sky-kiss", "kiss-hold", "neck-stretch", "palm-glide"], .sky),
               ], art: Art.Exercise.skyKiss, tint: .sage, isPro: true),
        Course(id: "wrinkle-eraser", title: "Soft Lines Routine",
               about: "Lines form where the face holds tension. These lessons teach the forehead, eyes and mouth to let go.",
               benefits: ["Relaxes the forehead", "Softens the eye area", "Eases the lines beside the mouth"],
               lessons: [
                   lesson("lines-1", "Forehead", ["temple-circles", "forehead-sweep", "bridge-slide", "brow-lift"], .butter),
                   lesson("lines-2", "Eyes", ["feather-tap", "eye-frame", "temple-circles"], .sky),
                   lesson("lines-3", "Mouth", ["smile-press", "kiss-hold", "cheek-balloon", "palm-glide"], .blush),
               ], art: Art.Exercise.foreheadSweep, tint: .butter, isPro: true),
        Course(id: "glow-express", title: "Glow Express",
               about: "Short on time? Three fast sets that bring colour to the skin before a meeting or a night out.",
               benefits: ["Brings colour to the skin", "Takes a few minutes", "Leaves the face relaxed"],
               lessons: [
                   lesson("glow-1", "Warm", ["palm-glide", "feather-tap", "cheek-balloon"], .peach),
                   lesson("glow-2", "Lift", ["apple-lift", "brow-lift", "jaw-sweep"], .peach),
                   lesson("glow-3", "Calm", ["temple-circles", "neck-stretch"], .sky),
               ], art: Art.Exercise.cheekBalloon, tint: .peach, isPro: true),
    ]

    // MARK: Activities (single sets; the first is free)

    static let activities: [Workout] = [
        Workout(id: "deep-relax", title: "Deep Relaxing",
                about: "Slow strokes and holds that take the day out of your face. Good before bed.",
                benefits: ["Relaxes the facial muscles", "Relieves pressure", "Helps you wind down"],
                exerciseIDs: ["temple-circles", "palm-glide", "forehead-sweep", "neck-stretch", "feather-tap", "temple-circles"], tint: .sky),
        Workout(id: "exquisite", title: "Exquisite Face Training",
                about: "A longer set with every lifting move in the app. Take a sip of water halfway.",
                benefits: ["Works every area", "Builds strength over time", "The full repertoire in one set"],
                exerciseIDs: ["palm-glide", "brow-lift", "eye-frame", "bridge-slide", "apple-lift", "cheek-balloon", "smile-press", "kiss-hold", "jaw-sweep", "sky-kiss"], tint: .blush, isPro: true),
        Workout(id: "muscle-activation", title: "Facial Muscle Activation",
                about: "Quick, lively reps to switch the muscles on before a longer routine.",
                benefits: ["Switches the muscles on", "A warm-up for any course", "Boosts circulation"],
                exerciseIDs: ["cheek-balloon", "kiss-hold", "apple-lift", "brow-lift", "sky-kiss", "feather-tap"], tint: .butter, isPro: true),
    ]

    static let allCourses: [Course] = targetAreas + signature + [guaShaCourse] + popular

    /// Lessons that belong to a PRO course.
    static let proLessonIDs: Set<String> = Set(allCourses.filter(\.isPro).flatMap(\.lessons).map(\.id))

    /// Any playable set by id, for "Recent Training".
    static func workout(id: String) -> Workout? {
        (ProgramConfig.workouts + activities + allCourses.flatMap(\.lessons)).first { $0.id == id }
    }

    private static func lesson(_ id: String, _ title: String, _ exercises: [String], _ tint: Tint) -> Workout {
        Workout(id: id, title: title, about: "", benefits: [], exerciseIDs: exercises, tint: tint)
    }
}
