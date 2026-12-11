import CoreGraphics
import CoreImage
import CoreImage.CIFilterBuiltins

/// Turns a picture into line work on the device with Core Image. Nothing is uploaded.
enum PhotoInk {
    private static let context = CIContext()

    /// A grey picture, dark where the ink goes, the same size as `image`.
    static func ink(from image: CGImage, style: InkStyle) -> CGImage? {
        let input = CIImage(cgImage: image)
        let extent = input.extent
        let white = CIImage(color: .white).cropped(to: extent)
        let output: CIImage?

        switch style {
        case .sketch:
            let lines = CIFilter.lineOverlay()
            lines.inputImage = input
            lines.nrNoiseLevel = 0.07
            lines.nrSharpness = 0.71
            lines.edgeIntensity = 1.2
            lines.threshold = 0.1
            lines.contrast = 50
            output = lines.outputImage?.composited(over: white)
        case .light:
            let mono = CIFilter.photoEffectMono()
            mono.inputImage = input
            let controls = CIFilter.colorControls()
            controls.inputImage = mono.outputImage
            controls.brightness = 0.28
            controls.contrast = 0.85
            controls.saturation = 0
            output = controls.outputImage
        case .bold:
            let noir = CIFilter.photoEffectNoir()
            noir.inputImage = input
            let controls = CIFilter.colorControls()
            controls.inputImage = noir.outputImage
            controls.brightness = 0.05
            controls.contrast = 1.25
            controls.saturation = 0
            output = controls.outputImage
        }

        guard let output else { return nil }
        return context.createCGImage(output.cropped(to: extent), from: extent, format: .L8, colorSpace: CGColorSpaceCreateDeviceGray())
    }

    /// The square cut out of `image` by a crop, redrawn at `side` pixels.
    static func crop(_ image: CGImage, to rect: CGRect, side: Int) -> CGImage? {
        guard let cut = image.cropping(to: rect.integral),
              let context = CGContext(
                data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
              ) else { return nil }
        context.interpolationQuality = .high
        context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: side, height: side))
        context.draw(cut, in: CGRect(x: 0, y: 0, width: side, height: side))
        return context.makeImage()
    }

    /// A quarter turn clockwise.
    static func rotated(_ image: CGImage) -> CGImage? {
        guard let context = CGContext(
            data: nil, width: image.height, height: image.width, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ) else { return nil }
        context.translateBy(x: 0, y: CGFloat(image.width))
        context.rotate(by: -.pi / 2)
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return context.makeImage()
    }
}
