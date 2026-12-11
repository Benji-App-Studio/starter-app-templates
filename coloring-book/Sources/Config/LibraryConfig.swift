import Foundation

/// The library: eight collections of four pages. Each page id is also the name of its PNG in
/// `Resources/Pages`. The first `freePagesPerCollection` pages of a collection are free.
enum LibraryConfig {
    static let freePagesPerCollection = 2
    /// The collection whose pages fill "5-minute colorings" on Home.
    static let quickCollectionID = "easy"

    static let collections: [PageCategory] = [
        collection("mandalas", "Mandalas", "Rings of petals, beads and stars that build outward from one calm centre.",
                   [0x7B3FA0, 0xE0568A], ["Petal Wheel", "Sun Dial", "Lotus Ring", "Star Lattice"]),
        collection("animals", "Animals", "A fox in the ferns, an owl at dusk, a cat asleep and a hummingbird mid-sip.",
                   [0xC7672B, 0xE9B44C], ["Fern Fox", "Night Owl", "Sleepy Cat", "Hummingbird"]),
        collection("flowers", "Flowers", "Bouquets, wreaths and garden beds with plenty of petals to work through.",
                   [0xD64B7A, 0xF2A65A], ["Peony Bouquet", "Sunflowers", "Wildflower Wreath", "Spring Vase"]),
        collection("easy", "Easy", "Big shapes and bold lines for a page you can finish in one sitting.",
                   [0x2A9D8F, 0x8ECAE6], ["Hot Air Balloons", "Cupcake", "Sailboat", "Mushroom House"]),
        collection("ocean", "Ocean", "Turtles, koi, seahorses and jellyfish drifting through coral and bubbles.",
                   [0x1D6FA3, 0x4FC3C8], ["Sea Turtle", "Koi Pond", "Seahorse Reef", "Jellyfish"]),
        collection("fantasy", "Fantasy", "A dragon on its gems, a unicorn under the moon, a castle and a phoenix.",
                   [0x4B3F9E, 0xB05BC4], ["Gem Dragon", "Moon Unicorn", "Hilltop Castle", "Phoenix"]),
        collection("patterns", "Patterns", "Edge-to-edge paisley, tiles, fans and honeycomb for steady, repeating work.",
                   [0x2F6F4F, 0xD9A441], ["Paisley", "Tilework", "Deco Fans", "Honeycomb"]),
        collection("portraits", "Portraits", "Faces framed by flowers, curls, a sun hat and a visor full of planets.",
                   [0xA6453A, 0xE7A27A], ["Flower Crown", "Headphones", "Sun Hat", "Astronaut"]),
    ]

    private static func collection(_ id: String, _ title: String, _ blurb: String, _ tint: [UInt32], _ pages: [String]) -> PageCategory {
        PageCategory(
            id: id,
            title: title,
            blurb: blurb,
            tint: tint,
            pages: pages.enumerated().map { index, name in
                ColoringPage(id: "\(id)-\(index + 1)", title: name, categoryID: id, isFree: index < freePagesPerCollection)
            }
        )
    }
}
