import CoreImage
import CoreImage.CIFilterBuiltins
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Develops photos. Pure Core Image, off the main actor, one shared context. Previews render small;
/// saving renders full size. No UIKit, so the same file runs in the macOS contact-sheet script.
actor FilmEngine {
    static let shared = FilmEngine()

    private let context = CIContext(options: [.cacheIntermediates: false])
    private let sRGB = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
    private var cubes: [String: Data] = [:]

    /// Renders `source` through `recipe`, with the long edge at most `maxPixel` (nil = full size).
    func render(_ source: SourceImage, recipe: EditRecipe, maxPixel: CGFloat?) -> RenderedImage? {
        let output = develop(source.ciImage, recipe: recipe, maxPixel: maxPixel)
        guard let cg = context.createCGImage(output, from: output.extent, format: .RGBA8, colorSpace: sRGB) else {
            return nil
        }
        return RenderedImage(cgImage: cg)
    }

    /// Renders and encodes as JPEG, for saving to the roll.
    func renderJPEG(_ source: SourceImage, recipe: EditRecipe, maxPixel: CGFloat?, quality: Double = 0.9) -> Data? {
        guard let rendered = render(source, recipe: recipe, maxPixel: maxPixel) else { return nil }
        return Self.jpeg(rendered.cgImage, quality: quality)
    }

    /// Downscales and encodes an image without changing its colour (thumbnails, stored originals).
    func encodeJPEG(_ source: SourceImage, maxPixel: CGFloat, quality: Double = 0.88) -> Data? {
        render(source, recipe: .original, maxPixel: maxPixel).flatMap { Self.jpeg($0.cgImage, quality: quality) }
    }

    static func jpeg(_ image: CGImage, quality: Double) -> Data? {
        let data = NSMutableData()
        guard let dest = CGImageDestinationCreateWithData(data, UTType.jpeg.identifier as CFString, 1, nil) else {
            return nil
        }
        CGImageDestinationAddImage(dest, image, [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary)
        guard CGImageDestinationFinalize(dest) else { return nil }
        return data as Data
    }

    // MARK: - Pipeline

    private func develop(_ input: CIImage, recipe: EditRecipe, maxPixel: CGFloat?) -> CIImage {
        var image = input.transformed(by: CGAffineTransform(translationX: -input.extent.minX, y: -input.extent.minY))
        let cropRect = recipe.crop.crop(image.extent).integral
        image = image.cropped(to: cropRect)
            .transformed(by: CGAffineTransform(translationX: -cropRect.minX, y: -cropRect.minY))

        if let maxPixel {
            let long = max(image.extent.width, image.extent.height)
            if long > maxPixel {
                let scale = maxPixel / long
                let lanczos = CIFilter.lanczosScaleTransform()
                lanczos.inputImage = image
                lanczos.scale = Float(scale)
                lanczos.aspectRatio = 1
                image = (lanczos.outputImage ?? image).cropped(
                    to: CGRect(x: 0, y: 0, width: floor(image.extent.width * scale), height: floor(image.extent.height * scale))
                )
            }
        }
        let extent = image.extent
        let look = recipe.preset.look
        let unit = max(extent.width, extent.height) / 2000

        // Film colour, mixed with the original by intensity.
        if recipe.presetID != FilmCatalog.original.id {
            let cube = CIFilter.colorCubeWithColorSpace()
            cube.inputImage = image
            cube.cubeDimension = Float(ColorCube.size)
            cube.cubeData = cubeData(for: recipe.preset)
            cube.colorSpace = sRGB
            if let filmed = cube.outputImage {
                image = mix(image, filmed, amount: recipe.intensity)
            }
        }

        image = adjust(image, recipe.adjust)

        let bloomAmount = look.bloom * recipe.intensity
        if bloomAmount > 0.01 {
            let bloom = CIFilter.bloom()
            bloom.inputImage = image
            bloom.radius = Float(24 * unit)
            bloom.intensity = Float(bloomAmount)
            image = bloom.outputImage?.cropped(to: extent) ?? image
        }

        if recipe.light != .none {
            image = applyLight(recipe.light, amount: recipe.lightAmount, to: image, unit: unit)
        }

        let grain = min(look.grain * recipe.intensity + recipe.adjust.grain * 0.8, 1)
        if grain > 0.01 { image = applyGrain(grain, to: image, unit: unit) }

        let vignette = min(look.vignette * recipe.intensity + recipe.adjust.vignette, 1.4)
        if vignette > 0.01 {
            let v = CIFilter.vignetteEffect()
            v.inputImage = image
            v.center = CGPoint(x: extent.midX, y: extent.midY)
            v.radius = Float(max(extent.width, extent.height) * 0.62)
            v.intensity = Float(vignette)
            v.falloff = 0.55
            image = v.outputImage?.cropped(to: extent) ?? image
        }

        return applyFrame(recipe.frame, to: image)
    }

    private func cubeData(for preset: FilmPreset) -> Data {
        if let cached = cubes[preset.id] { return cached }
        let data = ColorCube.data(for: preset.look)
        cubes[preset.id] = data
        return data
    }

    private func mix(_ base: CIImage, _ top: CIImage, amount: Double) -> CIImage {
        if amount >= 0.999 { return top }
        let dissolve = CIFilter.dissolveTransition()
        dissolve.inputImage = base
        dissolve.targetImage = top
        dissolve.time = Float(max(amount, 0))
        return dissolve.outputImage?.cropped(to: base.extent) ?? top
    }

    private func adjust(_ input: CIImage, _ a: Adjustments) -> CIImage {
        guard !a.isNeutral else { return input }
        var image = input
        let extent = input.extent
        if a.exposure != 0 {
            let f = CIFilter.exposureAdjust()
            f.inputImage = image
            f.ev = Float(a.exposure * 1.5)
            image = f.outputImage ?? image
        }
        if a.brightness != 0 || a.contrast != 0 || a.saturation != 0 {
            let f = CIFilter.colorControls()
            f.inputImage = image
            f.brightness = Float(a.brightness * 0.15)
            f.contrast = Float(1 + a.contrast * 0.35)
            f.saturation = Float(1 + a.saturation)
            image = f.outputImage ?? image
        }
        if a.highlights != 0 || a.shadows != 0 {
            let f = CIFilter.toneCurve()
            f.inputImage = image
            f.point0 = CGPoint(x: 0, y: 0)
            f.point1 = CGPoint(x: 0.25, y: 0.25 + a.shadows * 0.1)
            f.point2 = CGPoint(x: 0.5, y: 0.5 + (a.shadows + a.highlights) * 0.03)
            f.point3 = CGPoint(x: 0.75, y: 0.75 + a.highlights * 0.1)
            f.point4 = CGPoint(x: 1, y: 1)
            image = f.outputImage ?? image
        }
        if a.warmth != 0 {
            let f = CIFilter.colorMatrix()
            f.inputImage = image
            f.rVector = CIVector(x: 1 + a.warmth * 0.1, y: 0, z: 0, w: 0)
            f.gVector = CIVector(x: 0, y: 1 + a.warmth * 0.02, z: 0, w: 0)
            f.bVector = CIVector(x: 0, y: 0, z: 1 - a.warmth * 0.12, w: 0)
            image = f.outputImage ?? image
        }
        if a.sharpness > 0 {
            let f = CIFilter.sharpenLuminance()
            f.inputImage = image
            f.sharpness = Float(a.sharpness * 0.9)
            f.radius = 1.6
            image = f.outputImage ?? image
        }
        return image.cropped(to: extent)
    }

    private func applyGrain(_ amount: Double, to image: CIImage, unit: CGFloat) -> CIImage {
        let extent = image.extent
        guard let noise = opaqueNoise(extent) else { return image }
        let size = max(1, 1.4 * unit)
        let mono = CIFilter.colorMatrix()
        mono.inputImage = noise.transformed(by: CGAffineTransform(scaleX: size, y: size))
        let k = CGFloat(amount * 0.24)
        mono.rVector = CIVector(x: k, y: 0, z: 0, w: 0)
        mono.gVector = CIVector(x: k, y: 0, z: 0, w: 0)
        mono.bVector = CIVector(x: k, y: 0, z: 0, w: 0)
        mono.aVector = CIVector(x: 0, y: 0, z: 0, w: 0)
        mono.biasVector = CIVector(x: 0.5 - k / 2, y: 0.5 - k / 2, z: 0.5 - k / 2, w: 1)
        guard let grain = mono.outputImage?.cropped(to: extent) else { return image }
        let blend = CIFilter.overlayBlendMode()
        blend.inputImage = grain
        blend.backgroundImage = image
        return blend.outputImage?.cropped(to: extent) ?? image
    }

    private func applyLight(_ light: LightOverlay, amount: Double, to image: CIImage, unit: CGFloat) -> CIImage {
        let extent = image.extent
        let a = CGFloat(min(max(amount, 0), 1))
        var layer: CIImage?
        switch light {
        case .none:
            return image
        case .leak:
            let warm = CIFilter.radialGradient()
            warm.center = CGPoint(x: extent.minX, y: extent.minY + extent.height * 0.72)
            warm.radius0 = 0
            warm.radius1 = Float(extent.width * 0.85)
            warm.color0 = CIColor(red: 1, green: 0.32, blue: 0.08, alpha: 0.95 * a)
            warm.color1 = CIColor(red: 1, green: 0.32, blue: 0.08, alpha: 0)
            let gold = CIFilter.radialGradient()
            gold.center = CGPoint(x: extent.maxX, y: extent.minY + extent.height * 0.2)
            gold.radius0 = 0
            gold.radius1 = Float(extent.width * 0.55)
            gold.color0 = CIColor(red: 1, green: 0.78, blue: 0.3, alpha: 0.7 * a)
            gold.color1 = CIColor(red: 1, green: 0.78, blue: 0.3, alpha: 0)
            if let w = warm.outputImage, let g = gold.outputImage {
                layer = w.composited(over: g)
            }
        case .flare:
            let glow = CIFilter.radialGradient()
            glow.center = CGPoint(x: extent.minX + extent.width * 0.85, y: extent.maxY)
            glow.radius0 = Float(extent.width * 0.02)
            glow.radius1 = Float(extent.width * 0.6)
            glow.color0 = CIColor(red: 1, green: 0.95, blue: 0.82, alpha: 0.9 * a)
            glow.color1 = CIColor(red: 1, green: 0.6, blue: 0.4, alpha: 0)
            layer = glow.outputImage
        case .dust:
            layer = dustField(extent: extent, scratches: false, amount: a)
        case .scratches:
            layer = dustField(extent: extent, scratches: true, amount: a * 0.5)
        }
        guard let layer else { return image }
        let blend = CIFilter.screenBlendMode()
        blend.inputImage = layer.cropped(to: extent)
        blend.backgroundImage = image
        return blend.outputImage?.cropped(to: extent) ?? image
    }

    /// Core Image's noise has random alpha too; filters un-premultiply, so it must be made opaque
    /// first or near-transparent pixels blow up to huge values.
    private func opaqueNoise(_ extent: CGRect) -> CIImage? {
        CIFilter.randomGenerator().outputImage?.settingAlphaOne(in: extent.insetBy(dx: -extent.width, dy: -extent.height))
    }

    /// White specks or long vertical scratches, drawn into a small seeded bitmap and stretched over
    /// the photo. The same seed every time, so preview and save match.
    private func dustField(extent: CGRect, scratches: Bool, amount: CGFloat) -> CIImage? {
        let width = scratches ? 480 : 360
        let height = scratches ? 1 : Int((CGFloat(width) * extent.height / extent.width).rounded())
        var pixels = [UInt8](repeating: 0, count: width * height)
        var random = SeededRandom(seed: scratches ? 7 : 11)
        let marks = scratches ? 5 : 160
        for _ in 0..<marks {
            let x = Int.random(in: 0..<width, using: &random)
            let y = Int.random(in: 0..<height, using: &random)
            let level = UInt8(Double.random(in: 0.45...1, using: &random) * 255 * Double(amount))
            pixels[y * width + x] = level
            if !scratches, Bool.random(using: &random), x + 1 < width {
                pixels[y * width + x + 1] = level / 2
            }
        }
        let data = pixels.withUnsafeBufferPointer { Data(buffer: $0) }
        let bitmap = CIImage(
            bitmapData: data, bytesPerRow: width, size: CGSize(width: width, height: height),
            format: .L8, colorSpace: nil
        )
        let scaled = bitmap.transformed(by: CGAffineTransform(
            scaleX: extent.width / CGFloat(width), y: extent.height / CGFloat(height)
        ))
        let soft = CIFilter.gaussianBlur()
        soft.inputImage = scaled.clampedToExtent()
        soft.radius = Float(extent.width / CGFloat(width) * 0.35)
        return soft.outputImage?.cropped(to: extent)
    }

    private func applyFrame(_ frame: PhotoFrame, to image: CIImage) -> CIImage {
        let e = image.extent
        let short = min(e.width, e.height)
        let paper = CIColor(red: 0.97, green: 0.96, blue: 0.93)
        switch frame {
        case .none:
            return image
        case .instant:
            let side = short * 0.06
            return framed(image, left: side, right: side, top: side, bottom: short * 0.24, color: paper)
        case .border:
            let side = short * 0.045
            return framed(image, left: side, right: side, top: side, bottom: side, color: paper)
        case .strip:
            let band = short * 0.11
            let canvas = framed(image, left: band, right: band, top: band * 0.35, bottom: band * 0.35,
                                color: CIColor(red: 0.07, green: 0.06, blue: 0.05))
            let hole = band * 0.34
            let checker = CIFilter.checkerboardGenerator()
            checker.width = Float(hole)
            checker.color0 = CIColor(red: 0.9, green: 0.86, blue: 0.78)
            checker.color1 = CIColor(red: 0.07, green: 0.06, blue: 0.05)
            checker.sharpness = 1
            guard let holes = checker.outputImage else { return canvas }
            let c = canvas.extent
            let left = holes.cropped(to: CGRect(x: 0, y: 0, width: hole, height: c.height))
                .transformed(by: CGAffineTransform(translationX: (band - hole) / 2, y: 0))
            let right = holes.cropped(to: CGRect(x: 0, y: 0, width: hole, height: c.height))
                .transformed(by: CGAffineTransform(translationX: c.width - band + (band - hole) / 2, y: 0))
            return left.composited(over: right.composited(over: canvas)).cropped(to: c)
        }
    }

    private func framed(_ image: CIImage, left: CGFloat, right: CGFloat, top: CGFloat, bottom: CGFloat, color: CIColor) -> CIImage {
        let e = image.extent
        let canvasRect = CGRect(x: 0, y: 0, width: (e.width + left + right).rounded(), height: (e.height + top + bottom).rounded())
        let canvas = CIImage(color: color).cropped(to: canvasRect)
        let placed = image.transformed(by: CGAffineTransform(translationX: left, y: bottom))
        return placed.composited(over: canvas).cropped(to: canvasRect)
    }
}
