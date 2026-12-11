import Foundation

/// The free shelf of workbooks. Edit, add or remove entries; covers are `workbook-<id>` assets.
enum WorkbookConfig {
    static let workbooks: [Workbook] = [
        Workbook(
            id: "florals",
            title: "Loose Florals",
            summary: "Petals, stems and leaves in quick, relaxed marks.",
            exercises: [
                "Fill the page with leaves, each in three strokes",
                "Five petals around a dot, ten times over",
                "A single stem bending in the wind",
                "A jar of wildflowers in watercolour",
                "Your favourite flower, as big as the page",
            ],
            band: 0xC2553A
        ),
        Workbook(
            id: "shapes",
            title: "Shapes and Shadows",
            summary: "Spheres, cubes and cylinders, and the light that falls on them.",
            exercises: [
                "Draw ten circles, then shade them into spheres",
                "A cube from three different angles",
                "A cylinder and its shadow",
                "Stack three shapes into a tower",
                "Find a sphere, cube and cylinder around you",
            ],
            band: 0x5E5A52
        ),
        Workbook(
            id: "landscapes",
            title: "Pocket Landscapes",
            summary: "Tiny scenes in small frames: hills, roads, trees and sky.",
            exercises: [
                "Three thumbnail frames, three skies",
                "A road that leads to a single tree",
                "Hills in four layers, light to dark",
                "A house at the end of a field",
                "The view from your window, made tiny",
            ],
            band: 0x6F7D4F
        ),
        Workbook(
            id: "creatures",
            title: "Little Creatures",
            summary: "Birds, beetles and snails built from simple shapes.",
            exercises: [
                "A round bird from two circles",
                "Three birds on one branch",
                "A snail and its spiral shell",
                "A beetle seen from above",
                "Your own creature, with a name",
            ],
            band: 0x2BB3A3
        ),
        Workbook(
            id: "stilllife",
            title: "Kitchen Still Life",
            summary: "Cups, pots and fruit on the table in front of you.",
            exercises: [
                "A cup, drawn three times faster each time",
                "Two pears touching",
                "A teapot in one line",
                "A striped cloth under a bowl",
                "Breakfast table, from above",
            ],
            band: 0x2F6FA8
        ),
        Workbook(
            id: "patterns",
            title: "Pattern Warm-ups",
            summary: "Zigzags, scallops and dots to loosen your hand.",
            exercises: [
                "A page of zigzags in five sizes",
                "Scallops in rows, then in circles",
                "Dots that make a gradient",
                "A checkerboard drawn by hand",
                "Mix four patterns into one quilt",
            ],
            band: 0xF2844B
        ),
    ]

    static func workbook(_ id: String?) -> Workbook? {
        workbooks.first { $0.id == id }
    }
}
