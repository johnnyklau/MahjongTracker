// swift-tools-version: 6.0
// Builds the app's pure game logic (MahjongTracker/Core) on its own so it can be
// tested with `swift test`. The app target compiles the same files directly.
import PackageDescription

let package = Package(
    name: "MahjongCore",
    platforms: [.macOS(.v14), .iOS(.v17)],
    products: [.library(name: "MahjongCore", targets: ["MahjongCore"])],
    targets: [
        .target(name: "MahjongCore", path: "MahjongTracker/Core"),
        .testTarget(name: "MahjongCoreTests", dependencies: ["MahjongCore"], path: "Tests/MahjongCoreTests"),
    ]
)
