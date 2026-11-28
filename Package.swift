// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MediScribeUtilities",
    platforms: [.macOS(.v13)],
    products: [.library(name: "MediScribeUtilities", targets: ["MediScribeUtilities"])],
    targets: [
        .target(name: "MediScribeUtilities", path: "Shared"),
        .testTarget(name: "MediScribeUtilitiesTests", dependencies: ["MediScribeUtilities"], path: "Tests")
    ]
)
