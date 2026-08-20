// swift-tools-version:5.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "EmrtdKit",
    platforms: [.iOS("15.0")],
    products: [
        .library(
            name: "EmrtdKit",
            targets: ["EmrtdKit"]),
    ],
    dependencies: [
        .package(url: "https://github.com/krzyzanowskim/OpenSSL-Package.git", .upToNextMinor(from: "3.6.0001")),
    ],
    targets: [
        // Reference JPEG2000 codec. ImageIO cannot decode the advanced features some issuing
        // states use — Portuguese and Spanish passports are the documented cases — so the
        // portrait decode falls back to this rather than depending on the iOS version.
        //
        // OPJ_STATIC must not be defined: it declares the whole API
        // __attribute__((visibility("hidden"))), which compiles and then fails at link time
        // with every opj_ symbol missing.
        .target(
            name: "openjp2",
            path: "Sources/openjp2",
            // include/ holds only the public API headers. Pointing publicHeadersPath at
            // the target root instead would expose every internal header, and those assume
            // they are included after openjpeg.h rather than standing alone.
            publicHeadersPath: "include",
            cSettings: [.headerSearchPath(".")]),
        .target(
            name: "EmrtdKit",
            dependencies: [
              "openjp2",
              .product(name: "OpenSSL", package: "OpenSSL-Package")
            ],
            path: "Sources/EmrtdKit"),
        .testTarget(
            name: "EmrtdKitTests",
            dependencies: [
              "EmrtdKit",
              "openjp2",
              .product(name: "OpenSSL", package: "OpenSSL-Package")
            ],
            path: "Tests/EmrtdKitTests",
            resources: [.process("Fixtures")]),
    ]
)
