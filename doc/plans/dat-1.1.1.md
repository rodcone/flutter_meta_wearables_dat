# DAT 1.1.1 patch update

Both Flutter packages target stable **1.1.1**. The baseline is upstream main at `cccb0d5` (DAT 1.1.0). Both SDK changelogs report one fix. Camera streams could be limited to 500 kbps on connections capable of carrying higher bitrates. Consumers pick up the fix by upgrading and rebuilding. Actual bitrate depends on the glasses, connection and scene.

## iOS release triage

[Meta changelog](https://github.com/meta/meta-wearables-dat-ios/blob/09602d1/CHANGELOG.md) · [Sample and skill changes](https://github.com/meta/meta-wearables-dat-ios/compare/41d7900...09602d1) · [Shipped binary tag](https://github.com/meta/meta-wearables-dat-ios/releases/tag/1.1.1)

| Category | Relevance and evidence | Action |
| --- | --- | --- |
| Added | No entries. The three shipped Swift interfaces and generated documentation match 1.1.0. | No action. |
| Changed | No entries. CameraAccess updates its package pin. Swift still targets iOS 17.2. | Keep the existing stream configuration and deployment target. |
| Fixed | Relevant. Meta documents the 500 kbps camera bitrate limit. The device camera and core binaries differ between the two tags. | Adopt the 1.1.1 frameworks. |
| Removed | No entries. All plugin-facing Swift declarations are present. | No action. |

The binary comparison uses tags 1.1.0 and 1.1.1. SourceKitten regenerated the three interfaces from the staged device frameworks. They match the checked-in snapshots apart from trailing whitespace, including all 1,744 core, 1,181 camera and 983 mock documentation lines.

## Android release triage

[Meta changelog](https://github.com/meta/meta-wearables-dat-android/blob/ac96bd4/CHANGELOG.md) · [Sample and skill changes](https://github.com/meta/meta-wearables-dat-android/compare/73193a6...ac96bd4) · [Camera AAR](https://repo.maven.apache.org/maven2/com/meta/wearable/mwdat-camera/1.1.1/)

| Category | Relevance and evidence | Action |
| --- | --- | --- |
| Added | No entries. Core and mock DAT class signatures match across both Maven releases. | No action. |
| Changed | No entries. The camera AAR adds an integer parameter to the internal WarpTransport.sendVideoStartRequest method. The plugin uses StreamConfiguration and addCamera. The sample updates only its SDK pin. | Keep existing Kotlin call sites. |
| Fixed | Relevant. Meta documents the same camera bitrate fix on Android. | Adopt the 1.1.1 camera, core and mock dependencies. |
| Removed | No entries. The javap comparison found no removed plugin-facing symbols. | No action. |

## Implementation and verification

1. Replace the three iOS xcframeworks from the verified tag and run the existing arm64 simulator thinning script. Check each resulting device binary against the tag and both slice architectures against the manifest.
2. Update the DAT version in both Android build.gradle files. Keep Dart, native adapters, example behavior and reference snapshots as they are. The patch exposes no new camera or mock API. Display integration stays outside the plugin's scope.
3. Set both pubspecs and podspecs to 1.1.1, update the example's two local package resolutions, both changelogs, installation pins and current-version references. Preserve historical release notes.
4. Analyze and test both packages and the example, run the iOS lifecycle and Android JVM suites, build the iOS SwiftPM example, a separate CocoaPods consumer and the Android release APK, and run both publish dry-runs. Exercise fixture-backed MockDeviceKit streaming, photo and restart where available. Open a draft PR and obtain independent review.

## On-device checks

1. With MockDeviceKit on each platform, configure and pair glasses, power on and don, select a video and photo fixture, start streaming, capture a photo, stop and restart. Expect frames on both starts, a new texture on restart and the selected photo. Unpair at the end.
2. To measure this specific fix on physical glasses, repeat the same high-detail, moving scene at high quality with the same glasses, phone, transport and frame rate on 1.1.0 and 1.1.1. On iOS, sum encoded hvc1 frame bytes over a timed steady-state interval and convert to bits per second. On Android the Dart stream contains decoded I420; a transport/encoder bitrate measurement is required. Mock data and decoded frame sizes cannot demonstrate the link bitrate.
3. For real-device lifecycle checks, record the stream after doffing, folding and powering off separately. Enable background streaming, lock and unlock, and confirm frame delivery and a clean stop/restart. Observe thermal pause/recovery if it occurs during normal use.

## Device QA results

- iPhone 17 with MockDeviceKit delivered 12 and 11 HEVC frames on consecutive streams. Restart returned a fresh texture. The 320×240 captured JPEG decoded pixel-for-pixel identically to the fixture. The device unpaired and MockDeviceKit disabled successfully.
- The Android 17 Pixel 10 emulator delivered 10 raw I420 frames on each start from the HEVC fixture, with a fresh texture on restart. The captured bytes matched the supplied JPEG exactly. The mock capture reported HEIC for those JPEG bytes. Unpair and disable succeeded.
- The additional iOS Simulator build failed to resolve DAT types including AutoDeviceSelector, consistent with the previously documented simulator limitation. Actual glasses bitrate, radio behavior, and hardware power and thermal transitions remain unmeasured.
