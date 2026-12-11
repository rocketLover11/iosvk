// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "iosvk-swift",
    platforms: [.iOS(.v12)],
    products: [
        .library(name: "IOSVK", targets: ["IOSVK"]),
    ],
    targets: [
        .target(name: "CVulkan", path: "Sources/CVulkan"),
        .target(name: "IOSVK", dependencies: ["CVulkan"], path: "Sources/IOSVK"),
    ],
)