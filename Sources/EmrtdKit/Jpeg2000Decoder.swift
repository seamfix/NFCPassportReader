import CoreGraphics
import Foundation
// Swift Package Manager compiles the codec as its own module; CocoaPods compiles it into
// this one and exposes the C API through the pod's umbrella header instead.
#if SWIFT_PACKAGE
import openjp2
#endif

// ImageIO decodes most JPEG2000 but has regressed between iOS releases and rejects some
// encodings outright, so portraits fall back to the reference codec rather than depending
// on which iOS version a document happens to be read on.
enum Jpeg2000Decoder {

    private static let jp2Magic: [UInt8] = [0x00, 0x00, 0x00, 0x0C, 0x6A, 0x50, 0x20, 0x20]
    private static let codestreamMagic: [UInt8] = [0xFF, 0x4F, 0xFF, 0x51]

    static func looksLikeJpeg2000(_ data: Data) -> Bool {
        format(of: data) != nil
    }

    private static func format(of data: Data) -> OPJ_CODEC_FORMAT? {
        let head = [UInt8](data.prefix(8))
        if head.count >= 8, Array(head.prefix(8)) == jp2Magic { return OPJ_CODEC_JP2 }
        if head.count >= 4, Array(head.prefix(4)) == codestreamMagic { return OPJ_CODEC_J2K }
        return nil
    }

    static func decode(_ data: Data) -> CGImage? {
        guard let codec = format(of: data) else { return nil }

        // OpenJPEG buffers reads internally and tracks its own stream position, so a
        // hand written callback stream has to mirror that bookkeeping exactly. Its own
        // file stream already does, and a portrait is small enough that staging it costs
        // nothing on what is only the fallback path.
        let scratch = FileManager.default.temporaryDirectory
            .appendingPathComponent("sfxnfc-\(UUID().uuidString).jp2")
        guard (try? data.write(to: scratch, options: .atomic)) != nil else { return nil }
        defer { try? FileManager.default.removeItem(at: scratch) }

        guard let stream = opj_stream_create_default_file_stream(scratch.path, 1) else { return nil }
        defer { opj_stream_destroy(stream) }

        guard let decoder = opj_create_decompress(codec) else { return nil }
        defer { opj_destroy_codec(decoder) }

        var parameters = opj_dparameters_t()
        opj_set_default_decoder_parameters(&parameters)
        guard opj_setup_decoder(decoder, &parameters) == 1 else { return nil }

        var raw: UnsafeMutablePointer<opj_image_t>?
        guard opj_read_header(stream, decoder, &raw) == 1, let imagePointer = raw else { return nil }
        defer { opj_image_destroy(imagePointer) }

        guard opj_decode(decoder, stream, imagePointer) == 1,
              opj_end_decompress(decoder, stream) == 1 else { return nil }

        return render(imagePointer.pointee)
    }

    // Components arrive as separate planes which may be subsampled, of differing bit depth,
    // and signed. All three have to be normalised before the planes can be interleaved.
    private static func render(_ image: opj_image_t) -> CGImage? {
        let width = Int(image.x1) - Int(image.x0)
        let height = Int(image.y1) - Int(image.y0)
        guard width > 0, height > 0, image.numcomps > 0, let comps = image.comps else { return nil }

        let count = Int(image.numcomps)
        let usable = count >= 3 ? 3 : 1
        var planes: [[UInt8]] = []
        var factors: [(dx: Int, dy: Int, width: Int, height: Int)] = []

        for index in 0..<usable {
            let component = comps[index]
            guard let raw = component.data else { return nil }
            let componentWidth = Int(component.w)
            let componentHeight = Int(component.h)
            let precision = Int(component.prec)
            let shift = precision > 8 ? precision - 8 : 0
            let scale = precision < 8 ? (8 - precision) : 0
            let offset = component.sgnd == 1 ? (1 << (precision - 1)) : 0

            var plane = [UInt8](repeating: 0, count: componentWidth * componentHeight)
            for pixel in 0..<(componentWidth * componentHeight) {
                var value = Int(raw[pixel]) + offset
                if shift > 0 { value >>= shift } else if scale > 0 { value <<= scale }
                plane[pixel] = UInt8(clamping: value)
            }
            planes.append(plane)
            factors.append((Int(component.dx), Int(component.dy), componentWidth, componentHeight))
        }

        var pixels = [UInt8](repeating: 255, count: width * height * 4)
        for y in 0..<height {
            for x in 0..<width {
                for channel in 0..<3 {
                    let index = usable == 1 ? 0 : channel
                    let factor = factors[index]
                    let sx = min(x / max(factor.dx, 1), factor.width - 1)
                    let sy = min(y / max(factor.dy, 1), factor.height - 1)
                    pixels[(y * width + x) * 4 + channel] = planes[index][sy * factor.width + sx]
                }
            }
        }

        // sYCC has to be converted; sRGB and greyscale are already in the right space.
        if image.color_space == OPJ_CLRSPC_SYCC, usable == 3 {
            convertYccToRgb(&pixels, width: width, height: height)
        }

        let provider = CGDataProvider(data: Data(pixels) as CFData)
        guard let provider else { return nil }
        return CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
            provider: provider,
            decode: nil,
            shouldInterpolate: false,
            intent: .defaultIntent
        )
    }

    private static func convertYccToRgb(_ pixels: inout [UInt8], width: Int, height: Int) {
        for index in stride(from: 0, to: width * height * 4, by: 4) {
            let y = Double(pixels[index])
            let cb = Double(pixels[index + 1]) - 128.0
            let cr = Double(pixels[index + 2]) - 128.0
            pixels[index] = UInt8(clamping: Int(y + 1.402 * cr))
            pixels[index + 1] = UInt8(clamping: Int(y - 0.344136 * cb - 0.714136 * cr))
            pixels[index + 2] = UInt8(clamping: Int(y + 1.772 * cb))
        }
    }
}
