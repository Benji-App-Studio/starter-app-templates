import CoreImage
import Foundation

// Renders every film (and every overlay and frame) over the given photos into an output folder,
// using the app's own engine files. Run through scripts/film-sheet.sh.
let args = CommandLine.arguments.dropFirst()
guard let outDir = args.first else {
    FileHandle.standardError.write(Data("usage: film-sheet <out-dir> <photo>...\n".utf8))
    exit(1)
}
let photos = args.dropFirst().map { URL(fileURLWithPath: $0) }
let out = URL(fileURLWithPath: outDir)
try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)

let engine = FilmEngine()
var recipes: [(String, EditRecipe)] = FilmCatalog.withOriginal.map { ($0.id, EditRecipe(presetID: $0.id)) }
for light in LightOverlay.allCases where light != .none {
    recipes.append(("light-\(light.rawValue)", EditRecipe(presetID: "original", light: light, lightAmount: 0.8)))
}
for frame in PhotoFrame.allCases where frame != .none {
    recipes.append(("frame-\(frame.rawValue)", EditRecipe(presetID: "milkglass", frame: frame)))
}
recipes.append(("adjust", EditRecipe(presetID: "original", adjust: Adjustments(
    exposure: 0.2, contrast: 0.4, highlights: -0.5, shadows: 0.5, saturation: 0.3, warmth: 0.6, sharpness: 0.6
))))

for photo in photos {
    guard let data = try? Data(contentsOf: photo), let source = SourceImage(data: data) else { continue }
    let stem = photo.deletingPathExtension().lastPathComponent
    for (name, recipe) in recipes {
        let start = Date()
        guard let jpeg = await engine.renderJPEG(source, recipe: recipe, maxPixel: 900) else {
            print("FAILED \(stem) \(name)")
            continue
        }
        try jpeg.write(to: out.appendingPathComponent("\(stem)__\(name).jpg"))
        print(String(format: "%@ %@ %.0f ms", stem, name, Date().timeIntervalSince(start) * 1000))
    }
}
