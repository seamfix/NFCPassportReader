import XCTest
@testable import NFCPassportReader

final class Jpeg2000DecoderTests: XCTestCase {

    private func fixture(_ name: String, _ ext: String) throws -> Data {
        let url = try XCTUnwrap(Bundle.module.url(forResource: name, withExtension: ext))
        return try Data(contentsOf: url)
    }

    func testDecodesRawCodestream() throws {
        let image = try XCTUnwrap(Jpeg2000Decoder.decode(fixture("rgb", "j2k")))
        XCTAssertEqual(image.width, 64)
        XCTAssertEqual(image.height, 48)
    }

    func testDecodesJp2Container() throws {
        let image = try XCTUnwrap(Jpeg2000Decoder.decode(fixture("rgb", "jp2")))
        XCTAssertEqual(image.width, 64)
        XCTAssertEqual(image.height, 48)
    }

    func testDecodesGreyscaleAsRgb() throws {
        let image = try XCTUnwrap(Jpeg2000Decoder.decode(fixture("grey", "j2k")))
        XCTAssertEqual(image.width, 64)
        XCTAssertEqual(image.height, 48)
    }

    func testRejectsNonJpeg2000() {
        XCTAssertNil(Jpeg2000Decoder.decode(Data([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10])))
        XCTAssertFalse(Jpeg2000Decoder.looksLikeJpeg2000(Data([0x00, 0x01, 0x02, 0x03])))
    }

    // Lossless 5-3 wavelet, so the decoded pixels must match the encoder input exactly.
    func testPixelsAreExact() throws {
        let image = try XCTUnwrap(Jpeg2000Decoder.decode(fixture("rgb", "j2k")))
        let reference = try JSONDecoder().decode(Reference.self, from: fixture("reference", "json"))

        let bytesPerRow = image.width * 4
        var pixels = [UInt8](repeating: 0, count: bytesPerRow * image.height)
        let context = try XCTUnwrap(CGContext(
            data: &pixels, width: image.width, height: image.height,
            bitsPerComponent: 8, bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))

        var mismatches = 0
        for index in 0..<(image.width * image.height) {
            let expected = reference.rgb[index]
            for channel in 0..<3 where Int(pixels[index * 4 + channel]) != expected[channel] {
                mismatches += 1
            }
        }
        XCTAssertEqual(mismatches, 0, "decoded pixels differ from the encoder input")
    }

    private struct Reference: Decodable {
        let width: Int
        let height: Int
        let rgb: [[Int]]
    }
}
