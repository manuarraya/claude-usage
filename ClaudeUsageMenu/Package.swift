// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "ClaudeUsageMenu",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "ClaudeUsageMenu",
            path: "Sources/ClaudeUsageMenu",
            linkerSettings: [
                .linkedFramework("Security"),
                .linkedFramework("ServiceManagement")
            ]
        )
    ]
)
