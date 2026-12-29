// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "OmenKit",
    platforms: [.iOS(.v26), .macOS(.v26)],
    products: [.library(name: "OmenKit", targets: ["OmenKit"])],
    dependencies: [.package(url: "https://github.com/nickjmorrow/shared-ui", from: "0.15.2")],
    targets: [
        .target(name: "OmenKit", dependencies: [.product(name: "SharedUI", package: "shared-ui")]),
        .testTarget(name: "OmenKitTests", dependencies: ["OmenKit"]),
    ]
)
