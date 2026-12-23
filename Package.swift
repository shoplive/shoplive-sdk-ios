// swift-tools-version: 5.9
// Shoplive iOS SDK — XCFramework distribution manifest.
//
// Points at the XCFramework zips attached to each release tag via binary targets.

import PackageDescription

// MARK: - Release-managed
// The six values below are rewritten by scripts/release.sh. Do not edit them by hand.
// Before the first release the checksums are empty, so resolution failing is expected.

let sdkVersion        = "3.0.4"
let checksumCore      = "48ead8931ad910c4b76b4bff5d64cf7b009d4746e4a79cd100945ff2eefc426e"
let checksumPlayer    = "f3ef5db69bb63d88f397b558c04ca3685b2cd624a8096ba56689b34a66a80212"
let checksumStreamer  = "c26cb34aa3ebe5212e8fe4816b402d91b6256c22ee42f544322c4ecba0f1dd19"
let checksumRTCHelper = "ffa56bf81fca6ea04123b6722c5a1b3a4ac769a0657c1786ada366bd0dac1136"
let checksumWebRTC    = "30d43c4797d8e5eba0a98cc40e09dedb2b02582bd0e9f80d4978bf711daf6901"

// static 라이브러리 벌. 빈 값이면 이 버전에는 static 이 없고 product 도 만들지 않는다.
let checksumCoreStatic      = ""
let checksumPlayerStatic    = ""
let checksumStreamerStatic  = ""
let checksumRTCHelperStatic = ""

// MARK: -

let releaseBase = "https://github.com/shoplive/shoplive-sdk-ios/releases/download/\(sdkVersion)"

var package = Package(
    name: "ShopliveSDK",
    platforms: [
        // The whole streaming path is already on 15, so iOS 15 is the floor.
        .iOS(.v15)
    ],
    products: [
        // Two products, and only two. The three shared binaries below are listed inside each
        // product's targets rather than as products of their own, so integrators pick one
        // library and get everything it needs — and never import Core directly, because the
        // Player and Streamer modules re-export it (`@_exported import ShopliveCore`).
        .library(
            name: "ShoplivePlayerSDK",
            targets: [
                "ShoplivePlayerSDK",
                "ShopliveCore",
                "ShopLiveWebRTCHelperSDK",
                "WebRTC"
            ]
        ),
        .library(
            name: "ShopliveStreamerSDK",
            targets: [
                "ShopliveStreamerSDK",
                "ShopliveCore",
                "ShopLiveWebRTCHelperSDK",
                "WebRTC"
            ]
        )
    ],
    targets: [
        // Playback: one module covering both HLS and WebRTC, switched internally
        .binaryTarget(
            name: "ShoplivePlayerSDK",
            url: "\(releaseBase)/ShoplivePlayerSDK.xcframework.zip",
            checksum: checksumPlayer
        ),
        // Broadcasting: WebRTC and RTMP ingest
        .binaryTarget(
            name: "ShopliveStreamerSDK",
            url: "\(releaseBase)/ShopliveStreamerSDK.xcframework.zip",
            checksum: checksumStreamer
        ),
        // Shared core: auth, configuration, logging, networking (bundle id cloud.shoplive.core)
        .binaryTarget(
            name: "ShopliveCore",
            url: "\(releaseBase)/ShopliveCore.xcframework.zip",
            checksum: checksumCore
        ),

        // The two below are implementation detail, not part of the documented surface.
        // They ship because Player and Streamer link against them — verified in the generated
        // interfaces, both of which carry `import ShopLiveWebRTCHelperSDK` and `import WebRTC`.
        // Omitting either breaks module verification on the integrator's side.

        // Signalling helper shared by playback and broadcasting
        .binaryTarget(
            name: "ShopLiveWebRTCHelperSDK",
            url: "\(releaseBase)/ShopLiveWebRTCHelperSDK.xcframework.zip",
            checksum: checksumRTCHelper
        ),
        // Google WebRTC. A ~34MB dynamic framework, so it cannot be folded into the modules
        // that use it.
        .binaryTarget(
            name: "WebRTC",
            url: "\(releaseBase)/WebRTC.xcframework.zip",
            checksum: checksumWebRTC
        )
    ]
)

// MARK: - Static libraries

// 같은 모듈을 static 라이브러리로 빌드한 것이라 `import` 는 같다. 앱에는 dynamic 과 static 중 하나만 넣는다.
// WebRTC 는 dynamic 하나를 같이 쓴다.
if !checksumPlayerStatic.isEmpty {
    package.products += [
        .library(
            name: "ShoplivePlayerSDK-static",
            targets: [
                "ShoplivePlayerSDK-static",
                "ShopliveCore-static",
                "ShopLiveWebRTCHelperSDK-static",
                "WebRTC"
            ]
        ),
        .library(
            name: "ShopliveStreamerSDK-static",
            targets: [
                "ShopliveStreamerSDK-static",
                "ShopliveCore-static",
                "ShopLiveWebRTCHelperSDK-static",
                "WebRTC"
            ]
        )
    ]
    package.targets += [
        ("ShoplivePlayerSDK-static", checksumPlayerStatic),
        ("ShopliveStreamerSDK-static", checksumStreamerStatic),
        ("ShopliveCore-static", checksumCoreStatic),
        ("ShopLiveWebRTCHelperSDK-static", checksumRTCHelperStatic)
    ].map { name, checksum in
        .binaryTarget(name: name, url: "\(releaseBase)/\(name).xcframework.zip", checksum: checksum)
    }
}
