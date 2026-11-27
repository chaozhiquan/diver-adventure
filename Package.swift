// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "DiverAdventure",
    platforms: [.iOS(.v16)],
    targets: [
        .executableTarget(
            name: "DiverAdventure",
            path: "Sources/DiverAdventure",
            resources: [.process("Resources")]
        )
    ]
)
