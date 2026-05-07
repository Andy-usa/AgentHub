// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AgentHub",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "AgentHub",
            path: "Sources/AgentHub",
            swiftSettings: [.swiftLanguageMode(.v5)]
        )
    ]
)
