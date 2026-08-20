// swift-tools-version:5.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "NFCPassportReader",
    platforms: [.iOS("15.0")],
    products: [
        // Products define the executables and libraries produced by a package, and make them visible to other packages.
        .library(
            name: "NFCPassportReader",
            targets: ["NFCPassportReader"]),
    ],
    dependencies: [
        // Dependencies declare other packages that this package depends on.
        // .package(url: /* package url */, from: "1.0.0"),
        .package(url: "https://github.com/krzyzanowskim/OpenSSL-Package.git", .upToNextMinor(from: "3.6.0001")),
    ],
    targets: [
        // Reference JPEG2000 codec. ImageIO cannot decode the advanced features some issuing
        // states use — Portuguese and Spanish passports are the documented cases — so the
        // portrait decode falls back to this rather than depending on the iOS version.
        .target(
            name: "openjp2",
            path: "Sources/openjp2",
            publicHeadersPath: "include",
            // OPJ_STATIC must not be defined: it declares the whole API
            // __attribute__((visibility("hidden"))), which hides the symbols from every
            // other module and fails at link time.
            cSettings: [.headerSearchPath(".")]),
        // Targets are the basic building blocks of a package. A target can define a module or a test suite.
        // Targets can depend on other targets in this package, and on products in packages which this package depends on.
        .target(
            name: "NFCPassportReader",
            dependencies: [
              "openjp2",
              .product(name: "OpenSSL", package: "OpenSSL-Package")
            ]),
        .testTarget(
            name: "NFCPassportReaderTests",
            dependencies: [
              "NFCPassportReader",
              "openjp2",
              .product(name: "OpenSSL", package: "OpenSSL-Package")
            ],
            resources: [.process("Fixtures")]),
    ]
)
