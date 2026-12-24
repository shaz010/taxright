// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TaxRightEngine",
    platforms: [.macOS(.v13), .iOS(.v17)],
    products: [
        .library(name: "TaxRightEngine", targets: ["TaxRightEngine"])
    ],
    targets: [
        .target(
            name: "TaxRightEngine",
            path: "TaxRight",
            exclude: [
                "Assets.xcassets",
                "Info.plist",
                "PrivacyInfo.xcprivacy",
                "TaxRightApp.swift",
                "EstimatorStore.swift",
                "PrivacyLock.swift",
                "DisclaimerBanner.swift",
                "RootView.swift",
                "EstimatorFlow.swift",
                "SummaryExporter.swift"
            ],
            sources: ["TaxEngine.swift"]
        ),
        .testTarget(
            name: "TaxRightEngineTests",
            dependencies: ["TaxRightEngine"],
            path: "TaxRightEngineTests"
        )
    ]
)
