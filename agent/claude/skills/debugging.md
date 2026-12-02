# Debugging DAT integrations

## Quick diagnosis

```
App not connecting?
├── Developer Mode enabled in Meta AI app?
│   └── Resets after firmware updates — re-enable it
├── Meta AI app up to date? Glasses firmware up to date?
│   └── See https://wearables.developer.meta.com/docs/version-dependencies
├── Called requestAndroidPermissions() first? (Android only)
│   └── Must complete before any other DAT call
├── Registration deep link returning to app?
│   └── URL scheme must match between iOS/Android config and Developer Center
├── Camera permission granted?
│   └── Check getCameraPermissionStatus()
└── Device showing as active?
    └── Check activeDeviceStream()

Stream not starting?
├── Check streamSessionStateStream() — what state is it stuck in?
├── Check streamSessionErrorStream() — any errors?
├── On Android: MainActivity extends FlutterFragmentActivity?
│   └── FlutterActivity will NOT work — permission sheets fail
├── On Android: Maven Central configured?
│   └── DAT 1.0.x needs mavenCentral(), no token
└── Try restarting glasses:
    1. Power switch OFF
    2. Press and hold capture button
    3. Slide power switch ON
    4. Release capture button when LED turns red
```

## Registration deep link not returning

If `startRegistration()` opens Meta AI but the app never returns:

1. Verify URL scheme in iOS `Info.plist` (`CFBundleURLSchemes` and `MWDAT > AppLinkURLScheme`)
2. Verify URL scheme in Android `AndroidManifest.xml` (`<data android:scheme="..."/>`)
3. Both must match the scheme registered in the Meta Wearables Developer Center
4. The `MWDAT > AppLinkURLScheme` must include the `://` suffix (e.g., `myexampleapp://`)

## Stream errors

| Error code | Meaning | Action |
|------------|---------|--------|
| `thermalCritical` | Device thermal state critical | Streaming pauses automatically. Wait for device to cool down. |
| `thermalEmergency` | Legacy code; DAT 1.0 uses `deviceThermalEmergency` on both platforms | Stream stopped. Wait for cool down before retrying. |
| `peakPowerShutdown` | Device exceeded peak power limit | On Android keep a paused session. On iOS wait before restarting. |
| `batteryCritical` | Device battery critically low | Charge the glasses. Follow stream state on Android. |
| `deviceThermalEmergency` / `devicePeakPowerShutdown` / `deviceBatteryCritical` | Device-session-level variants (the session itself went down, not just the stream) | Same actions as the stream-level variants; the plugin recreates the session on the next `startStreamSession()`. |
| `deviceThermalCritical` | Device-session-level thermal warning — pauses like `thermalCritical`; the session stays up | Warn the user and keep rendering. Do not tear down. |
| `datAppOnTheGlassesUpdateRequired` | The on-device DAT app needs updating before streaming can work | Call `MetaWearablesDat.openDATGlassesAppUpdate()` to bounce the user to Meta AI. |
| `sessionEndedByDevice` | The device ended the session; the stream stops with it (**Android only**) | Tear the session down and let the user restart it. |
| `capabilityDenied` | The device refused the requested capability (**Android only**) | Check permissions; re-request camera access. |
| `dwaUnavailable` | The DAT Wearables App is unavailable on the glasses | Restart the glasses; check firmware. |
| `hingesClosed` | Closed hinges; removal can also trigger it on some device/firmware combinations, but does not always stop streaming | On Android keep the texture while paused. On iOS clear the ended preview and allow a fresh start. |
| `permissionDenied` | Camera permission denied | Request permission again or guide user to settings. |
| `deviceNotConnected` | Device disconnected | Check Bluetooth connection, restart glasses if needed. |
| `deviceNotFound` | No matching device | Ensure glasses are paired and in range. |
| `timeout` | Operation timed out | Retry the operation. |
| `videoStreamingError` | Stream failed | Stop and restart the session. |
| `internalError` | Internal SDK error | Check logs, restart the session. |
| `stoppedForBackground` | The app was backgrounded without background streaming enabled — the plugin ended the session on purpose | Not a fault. A terminal `stopped` follows; show a placeholder and let the user restart. |
| `frameStalled` | The stream still reports `streaming` but no frame has arrived for ~1.5s, so the preview is frozen | Restart: `stopStreamSession()` then `startStreamSession()`, and use the new texture ID. |

Photo-capture failure never reaches this stream — it rejects the `capturePhoto()` future with `CAPTURE_PHOTO_FAILED` instead, `details` carrying the granular reason (`photoCaptureFailed` / `photoCaptureTimeout` on iOS; `deviceDisconnected` / `notStreaming` / `captureInProgress` / `captureFailed` on Android).

### Frozen video after an error

Clear the texture and streaming flag on terminal errors such as `permissionDenied`, `deviceThermalEmergency`, `devicePeakPowerShutdown`, `deviceBatteryCritical`, `sessionEndedByDevice` or `insufficientSDKVersion`. On Android, stream-level `hingesClosed`, `thermalCritical`, `batteryCritical` and `peakPowerShutdown` can explain a pause. Keep the texture while paused and follow the stream state. On iOS, heat, low battery or peak power can prevent a stream from starting. A terminal `stopped` clears the preview on either platform.

### Frozen video with no error at all

Distinct from the above, and the reason `frameStalled` exists. Both SDKs can stop delivering frames while the stream state stays `streaming` — a transport stall is the common cause. Nothing is raised on `errorStream`, no state transition occurs, and the `Texture` holds its last frame indefinitely. Backgrounding the app appears to "fix" it only because that path tears the session down.

The plugin watches for this and emits `frameStalled` after ~1.5 seconds without a frame. Handle it by restarting the session; it does not clear itself. To observe frame delivery directly rather than wait for the code, subscribe to `videoFramesStream()` — it is emitted before the background gate, the FPS throttle and any decode on both platforms. Do **not** detect a freeze by rasterising with `captureStreamFrame()` and comparing pixels: a frozen stream is byte-identical to a camera pointed at something still.

Follow `streamSessionStateStream()` to distinguish a paused session from a stopped one.

## Android-specific issues

- **FlutterFragmentActivity required:** `FlutterActivity` does not extend `ComponentActivity`, so `ActivityResultLauncher` cannot register. Camera permissions will fail silently.
- **Dependency resolution:** DAT 1.0.x uses Maven Central; no GitHub token is required.
- **SDK not initialized:** If `requestAndroidPermissions()` is not called (and granted) before other DAT calls, device discovery will not work.

## iOS-specific issues

- **Minimum iOS 17.2:** The DAT xcframeworks require iOS 17.2+. Set `IPHONEOS_DEPLOYMENT_TARGET = 17.2` in Xcode.
- **Missing Info.plist keys:** Missing Bluetooth or external accessory entries will cause silent failures.

## Glasses restart procedure

1. Switch the power button to off
2. Press and hold the capture button, then slide the power switch on
3. Release the capture button when the LED turns red (don't wait until white)

## Useful links

- [Known Issues](https://wearables.developer.meta.com/docs/knownissues)
- [Version Dependencies](https://wearables.developer.meta.com/docs/version-dependencies)
- [FAQ](https://developers.meta.com/wearables/faq/)
- [Report a bug](https://wearables.developer.meta.com/devcenter/feedback/)

DAT 1.0 compatibility: `insufficientSDKVersion` is terminal and requires an app update; `dwaOutOfStuRange` is a nonblocking warning and must not stop or restart the stream. The plugin retains app-initiated registration; Meta-AI-initiated registration requests remain unexposed. Experimental camera audio is available on iOS and Android starting with plugin 1.0.1, in development/beta release channels only. Motion, inputs, speech, and standalone photo capabilities remain unexposed.
