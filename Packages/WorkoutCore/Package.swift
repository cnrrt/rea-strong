// swift-tools-version: 6.2
// Foundation-only logic shared by the app. `swift test --package-path Packages/WorkoutCore`
// runs on Linux and macOS; scripts/ci.sh and scripts/ios-test.sh both run it.
import PackageDescription

let package = Package(
    name: "WorkoutCore",
    products: [
        .library(name: "WorkoutCore", targets: ["WorkoutCore"]),
    ],
    targets: [
        .target(name: "WorkoutCore"),
        .testTarget(name: "WorkoutCoreTests", dependencies: ["WorkoutCore"]),
    ]
)
