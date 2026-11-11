// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "OmenKit",
    platforms: [.iOS(.v26), .macOS(.v26)],
    products: [.library(name: "OmenKit", targets: ["OmenKit"])],
    targets: [
        .target(name: "OmenKit"),
        .testTarget(name: "OmenKitTests", dependencies: ["OmenKit"]),
    ]
)
