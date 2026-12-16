import Foundation

/// A Home Screen icon the person can pick. Each alternate is an AppIcon set in the asset catalog
/// and is listed in `ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES` in project.yml.
struct AppIconOption: Identifiable, Hashable {
    let id: String
    let title: String
    /// The alternate icon set, nil for the primary icon.
    let setName: String?

    /// The small picture of the icon shown in the picker.
    var preview: String { "icon-\(id)" }

    static let all: [AppIconOption] = [
        AppIconOption(id: "primary", title: "Ivory", setName: nil),
        AppIconOption(id: "dusk", title: "Dusk", setName: "AppIcon-Dusk"),
        AppIconOption(id: "sage", title: "Sage", setName: "AppIcon-Sage"),
        AppIconOption(id: "ink", title: "Ink", setName: "AppIcon-Ink"),
        AppIconOption(id: "blush", title: "Blush", setName: "AppIcon-Blush"),
        AppIconOption(id: "sky", title: "Sky", setName: "AppIcon-Sky"),
        AppIconOption(id: "night", title: "Night", setName: "AppIcon-Night"),
        AppIconOption(id: "clouds", title: "Clouds", setName: "AppIcon-Clouds"),
        AppIconOption(id: "lake", title: "Lake", setName: "AppIcon-Lake"),
    ]
}
