# DAT 1.1.0 migration

Both Flutter packages target stable **1.1.0**. The baseline is upstream main at `8de9d8f`, including DAT 1.0.1 and glasses microphone support on both platforms. Preflight found the three iOS frameworks in the tag and both POMs and AARs for all three Android coordinates on Maven Central.

The maintainer selected stable 1.1.0 and Android refusal reporting via `registrationStateStream().listen(..., onError: ...)`. Consumers should attach an error handler before starting registration; an unhandled refusal reaches the Dart zone.

[Meta’s iOS changelog](https://github.com/meta/meta-wearables-dat-ios/blob/41d7900/CHANGELOG.md) · [Meta’s Android changelog](https://github.com/meta/meta-wearables-dat-android/blob/73193a6/CHANGELOG.md)

## Implementation plan

1. Replace the three iOS frameworks with the verified 1.1.0 payload, thin simulator binaries, and refresh the validated SourceKit interfaces in `doc/ios`. Keep the 17.2 deployment target. Update the Swift session error mapper for `notRegistered` and the registration error message for unauthorized apps. Preserve the existing method-channel error envelopes and raw iOS registration error detail.
2. Update the two Gradle DAT pins. Map Android session creation's typed `NOT_REGISTERED` to `notRegistered` on the existing stream-error channel. Surface asynchronous registration refusal on the existing registration state channel so a denied registration can be explained even when Meta AI never opens. Validate SDK-driven unregistration and terminal propagation through the existing lifecycle.
3. Preserve the public Dart method signatures. Document registration prerequisites, asynchronous Android registration errors and the iOS photo timeout. In the example, show registration failures and keep the preview/session available during Android stream-level hinge, thermal, battery or peak-power pauses. Disable photo capture while paused. Keep session-level terminal handling. Test representative pause, recovery and terminal transitions.
4. Update versions, lockfile path references, both changelogs, README and installed agent instructions. Explain how hosts migrate the removed crash-only opt-out to the combined analytics setting; document Meta's Bluetooth Classic App Review guidance. The example already uses the combined flags.
5. Keep new session pause/resume controls, optional mock switches, UI automation and experimental/display capabilities outside the Dart surface. They would require new API and QA scope. Keep the existing transport choice and prior iOS locked-background limitation.

## Platform triage

### iOS DAT 1.0.1 to 1.1.0

Binary tags 1.0.1 (0bd3692) and 1.1.0 (2c772e0). Sample and skills use main-branch release commits bbae597 and 41d7900. The iOS tags contain binaries and omit samples/skills. Compare source commits for the latter.

|Category|Item|Relevance and evidence|Action|
|---|---|---|---|
|Added|DeviceSession pause/resume|Optional. Core exports both methods, while the plugin exposes camera stream lifetime and never initiates a pause. The lifecycle skill still says to wait when the device pauses itself.|Defer a public pause API.|
|Added|DeviceSessionError.notRegistered|Relevant. Present in Core enum. The current switch falls through to unknown; swiftc diagnoses the missing case.|Adopt explicit error mapping.|
|Added|RegistrationError.unauthorized|Relevant. Present in Core enum. The startRegistration catch currently reports unknown with its rawValue; swiftc diagnoses the missing case.|Adopt a clear message; retain REGISTRATION_ERROR and its SDK rawValue.|
|Added|cancelRegistration(returnToMetaAI:)|Outside current surface. No host-initiated cancellation or Meta AI-initiated registration workflow is implemented. Core exports the overload.|Defer.|
|Added|MockGlassesServices update requirements|Optional mock capability. Both setters appear in MockDevice binary. Sample adds controls. Existing callers never set them.|Defer public mock controls to a dedicated feature.|
|Added|MockDeviceTestClient.kit|XCUITest-only client in separate xcframework. Neither package links it.|No action.|
|Added|MockDeviceTestGlasses.services, including display, motion, and voice|XCUITest-only API in separate client. Display is out of scope.|No action.|
|Added|Bundled MockDevice MCP|External developer tooling. Requires opening native test-server; neither plugin starts it.|No action.|
|Changed|createSession while unregistered|Relevant. Core interface documents it throws notRegistered. Start already catches DeviceSessionError and emits its mapped code before returning DEVICE_SESSION_ERROR.|Adopt the new event code.|
|Changed|Unregistration stops active sessions|Relevant. Core state stream yields terminal stopped; plugin observes it, tears down texture and drops the stale reference. Sample identities its observers for retry, but that is a different workflow.|Already covered. Hardware QA: unregister during streaming and register afresh.|
|Changed|Start refusal emits thermalHot, batteryLow, peakPowerLimit|Relevant. All three are in the camera binary and already mapped to thermalCritical, batteryCritical, peakPowerShutdown. Thermal startup refusal can end a stream that never became active; observe the stopped state even after a thermal warning.|Already mapped. Qualify public docs which promise thermalCritical always pauses.|
|Changed|10-second SDK photo timeout|Relevant. Camera emits existing photoCaptureFailed. Dedicated listener settles the capture; 15s plugin backstop handles no-callback failures.|Keep fallback. Document observed SDK timeout separately.|
|Changed|startTestServer throws typed testServerUnavailable|Outside current surface; mock companion does not open a native test server.|No action.|
|Deprecated|MockVoiceInvocationKit old event names|Outside current surface, native methods unused.|No action.|
|Deprecated|MockDeviceTestClient flat API|Separate unvendored XCUITest client. No calls in plugin.|No action.|
|Removed|MWDAT.CrashReporting.OptOut|Relevant. README previously advised a separate key. Upstream README and change log identify MWDAT.Analytics.OptOut as the single switch. Example already opts out via Analytics.|Migrate README and release notes; existing host apps with only CrashReporting opt-out must migrate.|
|Fixed|No upstream Fixed section|Explicitly absent.|No action.|

Additional binary changes include Objective-C standalone photo wrappers. Plugin calls Swift streaming photo API, so no adapter additions. SDK setup guide prefers Wi-Fi/BLE and warns that declaring external accessory entries can trigger a demand for an MFi PPID. It still lists intentional Bluetooth Classic as an option, and the 1.1.0 Stream.capturePhoto generated interface documents BTC or WiFi as high-bandwidth leases. Do not silently change example transport or assert a physical result. Verify the default example setup on device.

Validated SourceKitten candidates retain the 3-line reference headers, source declaration structure and documentation. Old/new doc-comment line counts: Core 1679/1744; Camera 1008/1181; Mock 1015/983. Old/new declaration token counts: 569/564; 305/388; 346/356. Real device binary minimum stays iOS 17.2 for all three frameworks. All production Swift files in core and companion typechecked against the staged 1.1.0 device frameworks with Xcode 27 and Flutter's real iOS framework. Only the two newly missing enum cases were diagnosed in addition to preexisting warnings. A full linked build for both integration routes remains in Phase 6.

### Android, DAT 1.0.1 to 1.1.0

Comparison refs are f4371bc (1.0.1) and 73193a6 (1.1.0) in Meta’s Android repository. Maven Central supplied core, camera and mockdevice AARs for both versions. Compared public javap output from all three modules at both versions, verified plugin SDK imports including CameraKt.addCamera, and inspected bytecode for session creation, unregistration and manifest flags. Reviewed changes under plugins/mwdat-android/skills and samples/CameraAccess.

| Category | Upstream change | Relevance / evidence | Action |
|---|---|---|---|
| Added | DeviceSession.pause() / resume() | Available in the core AAR. The session-lifecycle guide confirms STARTED→PAUSED→STARTED preserves capabilities. The Flutter plugin already exposes stream state and keeps a paused stream. | Defer explicit controls. Adding a device-session control API needs a decision about public session ownership and example UI. |
| Added | DeviceSessionError.NOT_REGISTERED | Core enum and createSession bytecode confirm the case. Current plugin collapses it to unexpectedError. | Adopt a stable notRegistered error on the stream-session error channel. |
| Added | RegistrationError.UNAUTHORIZED | Core AAR exposes UNAUTHORIZED, startRegistration(Activity) returns void and registrationErrorStream is the asynchronous failure channel. A rejected app never opens Meta AI. | Adopt unauthorized through the registration state stream’s existing platform error path. Preserve the startRegistration launch acknowledgement. |
| Added | MockDeviceKitConfig.isDevMode | Nullable field in mock AAR, unchanged behaviour on the default enable() path the plugin uses. | Defer new Dart mock dev-mode toggle. |
| Added | Mock update requirement controls | Both methods present on MockGlassesServices; CameraAccess adds an update-required demo and retry button. | Defer new Dart mock controls. Existing update navigation already covers release adoption. |
| Added | MockDevice MCP | Meta’s mockdevice-mcp skill drives a native debug test server; the released Flutter plugin does not ship that host. | No action, tooling outside the Flutter runtime. |
| Changed | Session creation requires registration | WearablesImpl.createSession now checks registration and returns NOT_REGISTERED. | Preserve the SDK error via the typed mapper. Existing registration flow already precedes streaming. |
| Changed | Unregistering stops all sessions | WearablesImpl.stopAllSessions stops registered DeviceSessions. The camera stream reaches terminal state and Dart observes it. Restart creates a new DeviceSession after registration. | Preserve terminal cleanup, verify that unregistering while streaming clears the preview and re-registration opens a new stream. |
| Changed | Fold/removal, heat, battery and peak power pause notifications | WarpEventCoordinator maps incoming pause reasons. Camera StreamError enum includes HINGE_CLOSED, THERMAL_HOT, BATTERY_LOW and PEAK_POWER_LIMIT. Existing mapper already distinguishes stream-level and session-level codes. | Retain wire codes. Correct consumers treating Android stream-level hingesClosed, batteryCritical and peakPowerShutdown as unconditionally terminal. Keep the texture while paused. |
| Deprecated | MockDeviceKitInterface.simulateRegistrationOutcome | Deprecated alias for setRegistrationResult in mock kit; plugin calls neither. | No action. |
| Deprecated | MockVoiceInvocationKit.hasConnectedApps() | New property on the experimental voice mock; no voice API usage. | No action. |
| Removed | CRASH_REPORTING_OPT_OUT manifest flag | DatConfiguration reads ANALYTICS_OPT_OUT and no longer reads CRASH_REPORTING_OPT_OUT. Example manifest already uses the combined flag. README still recommends the obsolete flag. | Update Android privacy instructions to the combined flag; explain separate control no longer exists. |
| Fixed | No items | No Fixed section in Meta’s Android 1.1.0 changelog. | No action. |
| Display | No release-specific entry | No display-facing API needed for camera or audio integration. | No action. |

## Verification and hardware handoff

Analyze core, mock and example, run all three Dart test suites, native iOS lifecycle tests and Android unit tests, build the release example with SwiftPM and Gradle, build a CocoaPods scratch consumer with both plugins, verify version pins and both publish dry-runs, and run independent PR review. Build checks do not establish device behavior.

1. Upgrade the example in place on iOS and Android. Register and grant camera access. With a deliberately unauthorized test app, expect a visible refusal without Meta AI opening. Starting before registration should fail. Unregister during an active stream, then register and start a fresh session.
2. Start, stop and restart with real glasses. Verify moving frames, capture a photo, and check optional microphone audio in an eligible release channel. On iOS check raw and HEVC.
3. On Android, observe stream state and error separately when folding and removing the glasses. A pause should retain the session and disable capture. While paused for more than two seconds, repeat the same start request and check it returns the existing texture ID. On resumption the same preview should accept photos. Also power the glasses off during a stream and confirm terminal cleanup. Observe naturally occurring heat or low-power events.
4. With background streaming off, lock the phone and verify intentional stop and manual restart. With it on, repeat lock/unlock and background/foreground transitions; on iOS record intermittent failures including codec and transport. Verify the app's chosen transport on physical devices.
5. In mock mode, configure registration/permissions, pair, power on, don, stream, capture, stop, restart and unpair. Real glasses are needed for transport, mic audio, physical power/hinge and lock behavior.

## Review-driven revisions

- Android CI adopted Flutter 3.50.1, which rejected the example's Gradle 8.14.3 before compiling the plugin. The example uses Gradle 9.5.0, AGP 9.3.1, and Kotlin 2.4.20. Both plugins honor the host's built-in Kotlin opt-out. CI uses JDK 21 for release lint, and core JVM tests use a Mockito version compatible with JDK 21. The example updates file_picker and share_plus for AGP 9 and requests original media for its HEVC mock camera feed.
- The maintainer retained package version 1.1.0 and selected pre-initialization protection for old crash-reporting opt-outs. Both the core and mock entry points must reject SDK access if the old flag is true and the combined opt-out does not preserve it. Valid opt-outs and hosts using default settings continue normally. Only plugin-managed initialization is covered. Verify the legacy-only, conflicting, migrated and default configurations independently.
- For manual privacy QA, start each platform's example with only the old crash opt-out enabled. Call either the core or mock plugin first. Expect `DAT_PRIVACY_MIGRATION_REQUIRED` and no registration or camera launch. Set the combined opt-out to true, rebuild, and repeat registration or mock pairing. A host that initializes native DAT separately must also migrate its configuration.

- The maintainer selected exact core/mock pins in mock install instructions and the companion podspec. Mixing prebuilt SDKs can prevent iOS launch. Previously published mock versions cannot enforce a constraint on newer core versions, particularly with SwiftPM path packages. Apps using the companion must update both direct pins together.
- Android DAT reports a resumed stream before its next video frame. Measure stalls from the start of the current streaming interval so a long pause cannot replace the texture or raise a premature watchdog event. Verify that a genuinely stalled resume still raises an error.
- The Android emulator played an HEVC file but returned a black photo for a selected red JPEG. The mock SDK opened the picker's filesystem path through ContentResolver, which requires a URI scheme. Convert local image paths to file URIs while retaining explicit URIs.

## Local verification

- Core, companion and example passed static analysis. All 47 Flutter tests passed (30 core, 4 mock, 13 example), including registration refusal and subsequent registration, Android pause and resume with the same texture, and session-level shutdown.
- The iOS privacy configuration and lifecycle/teardown checks passed, including 15 audio checks. The SwiftPM example built in release configuration. Device binaries match Meta’s tag. Simulator binaries are arm64. CocoaPods built an unsigned release consumer with both 1.1.0 pods. The isolated CocoaPods configuration preserved the global SwiftPM setting.
- Android release lint and packaging passed with JDK 21 on local Flutter 3.47.5. All 32 JVM tests passed (30 core, 2 example), including the legacy privacy predicate and the repeated start on a paused SDK stream. The latter regression failed before the fix. CI also builds the release APK on current Flutter stable.
- Tested with Xcode 27.0. Meta built these frameworks with Swift 6.4. Compatibility with older Xcode toolchains and physical glasses behavior remains unverified.
- All 13 documented package constraints admit 1.1.0. Mock installation examples pin both packages exactly. Final build, dry-run and review results are reported with the pull request.
