// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "wwe",
    platforms: [
        .macOS(.v12), .iOS(.v15)
    ],
    products: [
        .library(name: "wwe", targets: ["wwe"]),
    ],
    targets: [
        .target(
            name: "wwe",
            path: "src"
        ),
    ]
)
