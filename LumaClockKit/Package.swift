// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LumaClockKit",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "LumaClockCore", targets: ["LumaClockCore"]),
        .library(name: "LumaClockUI", targets: ["LumaClockUI"]),
        .executable(name: "lumaclock-icongen", targets: ["IconGen"])
    ],
    targets: [
        .target(
            name: "LumaClockCore",
            path: "Sources/LumaClockCore"
        ),
        .target(
            name: "LumaClockUI",
            dependencies: ["LumaClockCore"],
            path: "Sources/LumaClockUI"
        ),
        .executableTarget(
            name: "IconGen",
            dependencies: ["LumaClockCore"],
            path: "Sources/IconGen"
        ),
        .testTarget(
            name: "LumaClockCoreTests",
            dependencies: ["LumaClockCore", "LumaClockUI"],
            path: "Tests/LumaClockCoreTests"
        )
    ],
    swiftLanguageModes: [.v5]
)
