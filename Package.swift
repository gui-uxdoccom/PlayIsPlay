// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "PlayIsPlay",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "PlayIsPlayCore"),
        .executableTarget(name: "PlayIsPlay", dependencies: ["PlayIsPlayCore"]),
        .testTarget(name: "PlayIsPlayCoreTests", dependencies: ["PlayIsPlayCore"]),
    ]
)
