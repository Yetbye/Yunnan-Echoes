// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "YunnanEchoes",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "YunnanEchoes",
            targets: ["YunnanEchoes"]),
    ],
    targets: [
        .target(
            name: "YunnanEchoes",
            dependencies: [],
            path: "Sources"),
        .testTarget(
            name: "YunnanEchoesTests",
            dependencies: ["YunnanEchoes"],
            path: "Tests"),
    ]
)
