import Foundation

/// The bundled words, grouped by length. Any word here that uses the same letters as the puzzle
/// counts as right, so "STEAL" also accepts "LEAST", "SLATE" and "TALES".
enum WordList {
    static let words: [Int: [String]] = [
        3: ["CAT", "DOG", "SUN", "MAP", "CUP", "HAT", "BOX", "PEN", "OWL", "FOX", "ART", "RAT", "TAR",
            "EAR", "ARE", "ERA", "NOW", "OWN", "WON", "TEA", "EAT", "ATE", "BUS", "SUB", "TOP", "POT",
            "OPT", "KEY", "SKY", "ICE", "JAM", "LOG", "BAG", "WEB", "ZIP", "FIG", "BED", "ANT", "TAN"],
        4: ["STAR", "RATS", "ARTS", "TSAR", "LEAF", "MOON", "TREE", "FISH", "BOOK", "LAMP", "RAIN", "GAME",
            "MEAT", "TEAM", "MATE", "TAME", "POST", "STOP", "SPOT", "POTS", "TOPS", "OPTS", "BEAR", "BARE",
            "WOLF", "SNOW", "OWNS", "FROG", "SHIP", "HIPS", "LIME", "MILE", "SONG", "KITE", "DUCK", "PEAR",
            "REAP", "PARE", "NOTE", "TONE", "CAKE", "BELL", "GIFT", "MILK", "COIN", "ICON"],
        5: ["STEAL", "LEAST", "SLATE", "TALES", "TEALS", "HEART", "EARTH", "HATER", "APPLE", "BRAIN",
            "CHAIR", "PLANT", "LEMON", "MELON", "RIVER", "TIGER", "HOUSE", "CLOUD", "SMILE", "LIMES",
            "SLIME", "MILES", "OCEAN", "CANOE", "BREAD", "BEARD", "BARED", "DEBAR", "PIANO", "ROBOT",
            "SPOON", "STONE", "NOTES", "ONSET", "TONES", "WATER", "LIGHT", "NIGHT", "THING", "TRAIN",
            "HONEY", "SHAPE", "PHASE", "HEAPS", "PEACH", "CHEAP", "GRAPE", "PAGER", "SUGAR", "TOAST"],
        6: ["GARDEN", "DANGER", "GANDER", "RANGED", "PLANET", "ORANGE", "BUTTER", "CASTLE", "CLEATS",
            "SILENT", "LISTEN", "ENLIST", "TINSEL", "INLETS", "FOREST", "FOSTER", "SOFTER", "PENCIL",
            "WINTER", "SUMMER", "BRIDGE", "CAMERA", "DINNER", "FLOWER", "FOWLER", "PALACE", "JUNGLE",
            "ROCKET", "STREAM", "MASTER", "TAMERS", "SPRING", "THIRST", "WONDER", "MARBLE", "RAMBLE",
            "SECURE", "RESCUE", "RECUSE", "PUZZLE", "MEMORY", "NUMBER", "BUTTON", "PEPPER", "ANIMAL"],
        7: ["PAINTER", "PERTAIN", "REPAINT", "CHAPTER", "PATCHER", "TEACHER", "CHEATER", "HECTARE",
            "RECHEAT", "LIBRARY", "KITCHEN", "BALLOON", "BLANKET", "CAPTAIN", "DOLPHIN", "FREEDOM",
            "GALLERY", "HARVEST", "JOURNEY", "LANTERN", "MORNING", "PICTURE", "RAINBOW", "SCIENCE",
            "TEACUPS", "THEATER", "THEATRE", "UNICORN", "VOLCANO", "WEATHER", "WHETHER", "PROTEIN",
            "POINTER", "STATION", "PIANIST", "COMPASS", "DIAMOND", "FIREFLY", "MYSTERY", "PUZZLED"],
    ]

    static let shortest = 3
    static let longest = 7

    private static func key(_ word: String) -> String { String(word.sorted()) }

    /// Every listed word with the same letters as `word`, itself included.
    static func anagrams(of word: String) -> Set<String> {
        let letters = key(word)
        return Set((words[word.count] ?? []).filter { key($0) == letters })
    }

    static func random(length: Int) -> String {
        words[min(longest, max(shortest, length))]?.randomElement() ?? "BRAIN"
    }
}
