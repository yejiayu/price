// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Price",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "Price", targets: ["Price"])
    ],
    targets: [
        .executableTarget(
            name: "Price",
            path: "Sources/Price"
        )
    ]
)
