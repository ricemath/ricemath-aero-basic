// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "RiceMathAeroBasic",
    products: [
        .library(name: "RiceMathAeroBasic", targets: ["RiceMathAeroBasic"]),
        .executable(name: "RiceMathAeroBasicExample", targets: ["RiceMathAeroBasicExample"]),
    ],
    targets: [
        .systemLibrary(name: "CRiceMathAeroBasic", path: "Sources/CRiceMathAeroBasic"),
        .target(
            name: "RiceMathAeroBasic",
            dependencies: ["CRiceMathAeroBasic"],
            path: "Sources/RiceMathAeroBasic"
        ),
        .executableTarget(
            name: "RiceMathAeroBasicExample",
            dependencies: ["RiceMathAeroBasic"],
            path: "Sources/RiceMathAeroBasicExample"
        ),
        .testTarget(
            name: "RiceMathAeroBasicTests",
            dependencies: ["RiceMathAeroBasic"],
            path: "tests/RiceMathAeroBasicTests"
        ),
    ],
    swiftLanguageModes: [.v6]
)
