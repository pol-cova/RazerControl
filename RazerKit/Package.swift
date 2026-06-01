// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "RazerKit",
    platforms: [.macOS(.v13)],
    products: [
        .library(name: "RazerKit", targets: ["RazerKit"]),
    ],
    targets: [
        .target(name: "RazerKit"),
        .testTarget(name: "RazerKitTests", dependencies: ["RazerKit"]),
    ]
)
