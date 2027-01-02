import Foundation

/// The signs on the cloths. The first `freeCount` are free; the rest come with Pro.
enum TaskSymbols {
    static let freeCount = 24

    static let all: [String] = [
        "checkmark", "alarm.fill", "moon.fill", "figure.walk", "fork.knife", "cup.and.saucer.fill",
        "envelope.fill", "cart.fill", "book.fill", "briefcase.fill", "laptopcomputer", "phone.fill",
        "dumbbell.fill", "bed.double.fill", "shower.fill", "sparkles", "trash.fill", "house.fill",
        "car.fill", "tram.fill", "person.2.fill", "graduationcap.fill", "pencil", "music.note",
        "figure.run", "figure.yoga", "figure.pool.swim", "bicycle", "heart.fill", "pills.fill",
        "cross.case.fill", "leaf.fill", "drop.fill", "carrot.fill", "birthday.cake.fill", "gift.fill",
        "airplane", "suitcase.fill", "map.fill", "camera.fill", "paintbrush.fill", "gamecontroller.fill",
        "tv.fill", "film.fill", "headphones", "mic.fill", "guitars.fill", "pianokeys",
        "pawprint.fill", "dog.fill", "cat.fill", "tree.fill", "sun.max.fill", "cloud.rain.fill",
        "snowflake", "flame.fill", "bolt.fill", "lightbulb.fill", "brain.head.profile", "target",
        "flag.fill", "star.fill", "trophy.fill", "chart.bar.fill", "doc.text.fill", "folder.fill",
        "tray.full.fill", "calendar", "clock.fill", "timer", "hourglass", "bell.fill",
        "creditcard.fill", "banknote.fill", "basket.fill", "bag.fill", "tshirt.fill", "scissors",
        "hammer.fill", "wrench.and.screwdriver.fill", "washer.fill", "frying.pan.fill", "wineglass.fill", "mug.fill",
        "baby.carriage.fill", "figure.and.child.holdinghands", "hand.wave.fill", "bubble.left.fill", "video.fill", "globe",
        "building.2.fill", "storefront.fill", "stethoscope", "tooth.fill", "eye.fill", "face.smiling",
    ]

    static func isFree(_ symbol: String) -> Bool {
        guard let index = all.firstIndex(of: symbol) else { return true }
        return index < freeCount
    }

    /// A best guess from the name, so a typed thing gets a fitting sign before the person picks one.
    static func guess(for title: String) -> String {
        let words = title.lowercased().split { !$0.isLetter }
        let table: [(String, String)] = [
            ("email", "envelope.fill"), ("mail", "envelope.fill"), ("walk", "figure.walk"),
            ("run", "figure.run"), ("gym", "dumbbell.fill"), ("workout", "dumbbell.fill"),
            ("yoga", "figure.yoga"), ("swim", "figure.pool.swim"), ("lunch", "fork.knife"),
            ("dinner", "fork.knife"), ("breakfast", "cup.and.saucer.fill"), ("coffee", "cup.and.saucer.fill"),
            ("eat", "fork.knife"), ("cook", "frying.pan.fill"), ("shop", "cart.fill"), ("grocer", "cart.fill"),
            ("clean", "sparkles"), ("garbage", "trash.fill"), ("trash", "trash.fill"), ("read", "book.fill"),
            ("study", "graduationcap.fill"), ("work", "briefcase.fill"), ("meeting", "person.2.fill"),
            ("call", "phone.fill"), ("movie", "film.fill"), ("music", "music.note"), ("sleep", "bed.double.fill"),
            ("shower", "shower.fill"), ("doctor", "stethoscope"), ("dog", "pawprint.fill"), ("plant", "leaf.fill"),
            ("water", "drop.fill"), ("med", "pills.fill"), ("flight", "airplane"), ("travel", "suitcase.fill"),
            ("bike", "bicycle"), ("drive", "car.fill"), ("write", "pencil"), ("birthday", "birthday.cake.fill"),
            ("laundry", "washer.fill"), ("pay", "creditcard.fill"), ("bill", "banknote.fill"),
        ]
        // The start of a word, so that "run" is not found in "brunch".
        return table.first { entry in words.contains { $0.hasPrefix(entry.0) } }?.1 ?? "checkmark"
    }
}
