// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "iosvk-info",
    platforms: [.iOS(.v12)],
    products: [
        .executable(name: "iosvk-info", targets: ["IOSVKInfo"]),
    ],
    dependencies: [
        .package(path: "../iosvk-swift"),
    ],
    targets: [
        .executableTarget(
            name: "IOSVKInfo",
            dependencies: [
                .product(name: "IOSVK", package: "iosvk-swift"),
            ],
            path: "Sources/IOSVKInfo",
        )
    ]
)
