// swift-tools-version: 5.9
// Shoplive iOS SDK — XCFramework distribution manifest.
//
// Points at the XCFramework zips attached to each release tag via binary targets.

import PackageDescription

// MARK: - Release-managed
// The six values below are rewritten by scripts/release.sh. Do not edit them by hand.
// Before the first release the checksums are empty, so resolution failing is expected.

let sdkVersion        = "3.0.3"
let checksumCore      = "ad9fb3a75fdb24c09d92425deebce8bf113c1996b6cabd85b30e9d8856605032"
let checksumPlayer    = "2696ca66c4e285b6061ac892d23063e29ceb4bb3be5d07609fdf88bc03cc50eb"
let checksumStreamer  = "8c1692b6a2c1dd7940c33e325e689b3c9f05d9945d7c690a95b8cd8dd0e440a1"
let checksumRTCHelper = "d9d0666dbf9a996366ee372a2b49d6eab5f85eedec64a1384eb4c2556276b64e"
let checksumWebRTC    = "4e37cfe327366c568db387e6e212f8c21bf75d53a5a6f4add2afd8aea69f3688"

// static 라이브러리 벌. 빈 값이면 이 버전에는 static 이 없고 product 도 만들지 않는다.
let checksumCoreStatic      = ""
let checksumPlayerStatic    = ""
let checksumStreamerStatic  = ""
let checksumRTCHelperStatic = ""
let checksumWebRTCStatic    = ""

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
// static product 는 WebRTC 도 static 이다.
if !checksumPlayerStatic.isEmpty {
    package.products += [
        .library(
            name: "ShoplivePlayerSDK-static",
            targets: [
                "ShoplivePlayerSDK-static",
                "ShopliveCore-static",
                "ShopLiveWebRTCHelperSDK-static",
                "WebRTC-static"
            ]
        ),
        .library(
            name: "ShopliveStreamerSDK-static",
            targets: [
                "ShopliveStreamerSDK-static",
                "ShopliveCore-static",
                "ShopLiveWebRTCHelperSDK-static",
                "WebRTC-static"
            ]
        )
    ]
    package.targets += [
        ("ShoplivePlayerSDK-static", checksumPlayerStatic),
        ("ShopliveStreamerSDK-static", checksumStreamerStatic),
        ("ShopliveCore-static", checksumCoreStatic),
        ("ShopLiveWebRTCHelperSDK-static", checksumRTCHelperStatic),
        ("WebRTC-static", checksumWebRTCStatic)
    ].map { name, checksum in
        .binaryTarget(name: name, url: "\(releaseBase)/\(name).xcframework.zip", checksum: checksum)
    }
}
