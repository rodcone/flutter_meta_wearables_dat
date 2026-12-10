# Verification commands and environment traps

## Swapping the xcframeworks safely

The xcframeworks live in the **tag** trees of the iOS clone (its `main` has only sources). Preflight
already confirmed the tag carries all three, but order the swap so a mid-way failure can never leave
the repo with no frameworks: **extract and verify first, delete last.**

```bash
ROOT="$(git rev-parse --show-toplevel)"
IOS="$ROOT/doc/ios/meta-wearables-dat-ios"
CORE_FW="$ROOT/ios/flutter_meta_wearables_dat/Frameworks"
MOCK_FW="$ROOT/flutter_meta_wearables_dat_mock_device/ios/flutter_meta_wearables_dat_mock_device/Frameworks"
STAGE="$(mktemp -d)"

# 1. Extract to a staging dir
git -C "$IOS" archive "$VERSION" \
  MWDATCore.xcframework MWDATCamera.xcframework MWDATMockDevice.xcframework | tar -x -C "$STAGE"

# 2. Verify all three arrived with both slices before touching the vendored copies
for fw in MWDATCore MWDATCamera MWDATMockDevice; do
  simulator=ios-arm64_x86_64-simulator
  [ -d "$STAGE/$fw.xcframework/$simulator" ] || simulator=ios-arm64-simulator
  for slice in ios-arm64 "$simulator"; do
    binary="$STAGE/$fw.xcframework/$slice/$fw.framework/$fw"
    lipo "$binary" -verify_arch arm64 || { echo "FAIL: $binary needs arm64"; exit 1; }
  done
done

# 3. Swap
rm -rf "$CORE_FW/MWDATCore.xcframework" "$CORE_FW/MWDATCamera.xcframework"
rm -rf "$MOCK_FW/MWDATMockDevice.xcframework"
mv "$STAGE/MWDATCore.xcframework" "$STAGE/MWDATCamera.xcframework" "$CORE_FW/"
mv "$STAGE/MWDATMockDevice.xcframework" "$MOCK_FW/"
rmdir "$STAGE"

# 4. Thin (idempotent; converts ios-arm64_x86_64-simulator -> ios-arm64-simulator)
"$ROOT/scripts/thin-xcframeworks.sh"
```

If anything fails before step 3, the vendored frameworks are untouched and `git status` is clean.
If it fails after, `git checkout -- <Frameworks dir>` restores them — they are tracked.

## The full verification matrix

Run all of it. Order matters only in that the SwiftPM build must be followed by the CocoaPods
consumer check below.

```bash
ROOT="$(git rev-parse --show-toplevel)"; cd "$ROOT"

# 0. Capture the maintainer's GLOBAL Flutter SPM setting so it can be put back.
#    `flutter config` writes ~/.config/flutter/settings — machine state, not repo state.
SPM_WAS=$(flutter config --list | sed -n 's/.*enable-swift-package-manager: *//p')

# 1. Analyze both packages
dart analyze && (cd flutter_meta_wearables_dat_mock_device && dart analyze)

# 2. Test both packages (from each package root — see the cwd trap below)
flutter test && (cd flutter_meta_wearables_dat_mock_device && flutter test)

# 3. iOS — the example app builds via SwiftPM only. It is committed
#    deintegrated from CocoaPods (no Podfile) and pins the resolver in its own
#    pubspec, so the global setting does not affect it.
rm -rf example/ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/swiftpm
rm -rf example/ios/Runner.xcworkspace/xcshareddata/swiftpm
(cd example && flutter clean && flutter build ios --release --no-codesign)

# 4. iOS, podspec path — NOT covered by the example app any more. CI's
#    `cocoapods-build` job scaffolds a throwaway app and builds both plugins
#    through their podspecs. Reproduce by hand only if you changed source
#    paths, system frameworks or vendored frameworks; see doc/MAINTAINERS.md
#    ("Test Build") for the recipe.

# 5. Android. Match CI's Flutter channel and Gradle runtime JDK. The Android
# source/bytecode target is independent of the JDK that runs release lint.
(cd example && flutter build apk --release)
(cd example/android && ./gradlew :flutter_meta_wearables_dat:testDebugUnitTest :app:testDebugUnitTest)
python3 scripts/check-android-audio-tests.py

# 6. Publish dry-runs
dart pub publish --dry-run
(cd flutter_meta_wearables_dat_mock_device && dart pub publish --dry-run)

# 7. Confirm the global setting is still the value recorded in step 0.
flutter config --list | grep swift-package-manager
```

On macOS, use a separate temporary `XDG_CONFIG_HOME` in each build's subshell to isolate Flutter settings. If `~/.flutter_settings` exists, Flutter reads and writes that file even with `XDG_CONFIG_HOME` set. Back it up before changing either setting and restore the original file on exit, including when the build fails. This preserves unset SwiftPM and JDK preferences too.

For the CocoaPods consumer, run `flutter config --no-enable-swift-package-manager` in that subshell before scaffolding the app. Keep the same environment for pub and build commands. Confirm both plugin versions in `ios/Podfile.lock`.

For the Android build, a saved `jdk-dir` takes precedence over `JAVA_HOME`. In the Android subshell, use `flutter config --jdk-dir <CI-compatible JDK home>` to select the CI runtime (currently JDK 21). Release lint can fail on JDK 17 at `List.removeLast()`.

A dry-run warning about uncommitted package files is expected. Repeat both dry-runs from the clean commit before pushing.

## Trap: the build rewrites `example/pubspec.lock` on a mismatched Flutter

SwiftPM is now the committed baseline, so `flutter build ios` no longer migrates the pbxproj or guts
a `Podfile.lock` — both of those traps are gone with CocoaPods.

What does still churn is `example/pubspec.lock`. It is tracked, and `pub get` rewrites the
SDK-pinned transitives (`meta`, `vector_math`, `matcher`, `test_api`) to whatever the *running*
Flutter bundles. Building on an older pin than the one that generated the lock downgrades them:

```bash
git diff --stat example/pubspec.lock   # expect no diff; if there is one, check your Flutter version
```

Do not commit that downgrade. CI runs an unpinned `channel: stable`, so a lock generated by an older
local Flutter is churned straight back there, and the next maintainer on a different version churns
it again. It is noise in the diff, not a build failure.

Nothing will catch it for you: pub excludes lockfiles from the published archive by name, so a dirty
`example/pubspec.lock` leaves `dart pub publish --dry-run` at exit 0 with no warnings (verified). The
`dry-run` job only fails on modified files that *are* in the archive, which is why the
`analysis_options.yaml` churn broke it and this does not. Revert it:

```bash
git checkout -- example/pubspec.lock
```

If you made an intentional pbxproj edit this release (the deployment target is the usual one), verify
the final diff is only your intended lines:

```bash
git diff --stat example/ios/Runner.xcodeproj/project.pbxproj
```

## Trap: `pod` needs a UTF-8 locale

Run directly in a non-interactive shell, CocoaPods dies with
`Unicode Normalization not appropriate for ASCII-8BIT`. Always prefix:

```bash
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 pod install
```

`flutter build ios` runs `pod install` itself with a correct environment, so this only matters when
invoking `pod` by hand — which, now the example is deintegrated, means only the throwaway-app
podspec check in step 4.

## Trap: the shell working directory persists between commands

A `cd` in one Bash call carries into the next. After `cd flutter_meta_wearables_dat_mock_device`,
a bare `flutter test` runs the *mock* package's tests, which look superficially like a pass.
Use absolute paths or subshells (`(cd x && …)`) for anything where the wrong cwd would be silently
wrong rather than an error.

## Trap: Android artifact repository depends on the DAT version

DAT 1.0.0 moved the unchanged `com.meta.wearable:mwdat-*` coordinates to Maven Central.
Use `mavenCentral()` without credentials for 1.x. Check the target release README if an artifact
returns 404; a repository move is not proof of an unpublished release.

Pre-1.0 DAT Android artifacts come from GitHub Packages. A `401 Unauthorized` on
`com.meta.wearable:mwdat-*` means the token expired — it's `GITHUB_TOKEN` in the environment or
`github_token` in `example/android/local.properties`, and needs `read:packages` scope. CI reads the
`MWDAT_PACKAGES_TOKEN` repo secret for the same reason.

## Inspecting the Android SDK surface

To diff the Kotlin API across versions, extract both AARs from the Gradle cache and use `javap`:

```bash
CACHE=~/.gradle/caches/modules-2/files-2.1/com.meta.wearable
find $CACHE -name 'mwdat-camera-*.aar'      # locate old and new
mkdir -p /tmp/aar/new && (cd /tmp/aar/new && unzip -o <new>.aar && unzip -o classes.jar -d classes)
(cd /tmp/aar/new/classes && javap -cp . com.meta.wearable.dat.camera.Camera)
```

Do the same for the old version and diff the class lists. This is how the plugin's migration claims
get verified — for example, confirming that stopping a `Stream` removes only the `Stream` capability
while the `Camera` stays attached.

Do this work under the session scratchpad rather than `/tmp` when possible, and clean up after.

## Inspecting the iOS SDK surface

The authoritative source is the vendored interface, not the `doc/ios/*.swift` snapshot:

```bash
ios/flutter_meta_wearables_dat/Frameworks/MWDATCamera.xcframework/ios-arm64/MWDATCamera.framework/Modules/MWDATCamera.swiftmodule/arm64-apple-ios.swiftinterface
```

Two things it tells you that the changelog won't: whether an enum is `@frozen` (which decides
whether `@unknown default` is valid) and the exact deployment target the binary was built against.

Strings in the binary are occasionally the only way to confirm a behaviour change — e.g. finding
`NSBluetoothAlwaysUsageDescription` inside `MWDATCore` confirmed 0.9.0's mock-device Info.plist
enforcement.

## Release comparison refs and generated interfaces

Android does not necessarily publish Git release tags. Use the verified `Release <version>` commit
from `git log` when a version ref is absent; record both comparison SHAs in the plan. iOS release
tags still provide the framework payload.

For SourceKitten, use `source.request.editor.open.interface` with quoted string values for
`key.name` and `key.modulename`, `key.synthesizedextensions: 1`, and compiler arguments `-sdk`
(the `xcrun --sdk iphoneos --show-sdk-path` result), `-target arm64-apple-ios17.2`, and `-F` for
each staged framework's `ios-arm64` directory. Keep the request kind as a YAML UID (unquoted).
Write the request to a scratch `.yaml` file and pass its path to
`sourcekitten request --yaml <request.yaml>`. Read `key.sourcetext` from the JSON response,
validate doc comments and declarations, and preserve the existing reference-snapshot header
before writing the tracked dump.

A changelog can omit removed enum cases or inserted constructor parameters: DAT 1.0 removed iOS
registration timeout cases and inserted Android StreamConfiguration.audioCodec. Compare the
used symbols against binary interfaces before assuming unchanged call sites still compile.

## Physical iOS log evidence

Flutter stdout can omit native SDK details. Capture only the example app process with
`idevicesyslog -u <udid> -p Runner --no-colors`, and stop the collector after reproduction.
Use `xcrun devicectl device copy from --device <udid> --domain-type appDataContainer
--domain-identifier <example-bundle-id> --source Library/Caches/MetaWearablesDAT/Logs/MetaWearablesDAT.log
--destination <scratch-log>` for the SDK's own log. It can contain old, untimestamped entries:
compare before/after copies around one bounded reproduction before attributing an error to it.
Keep raw logs out of git and redact device identifiers from reports. A returned texture ID only
confirms startup acceptance; require streaming state and frame evidence before calling video verified.

Record whether hardware QA used an upgrade in place or a clean installation. During the DAT 1.0.0
run, the maintainer recovered streaming by deleting and reinstalling the example without changing
its Bluetooth Classic configuration. A clean-install comparison can help isolate persisted state,
but does not prove its cause or validate upgrades in place. Preserve failing logs first and obtain
the maintainer's agreement before deleting an app and its local data; never make reinstalling an
automatic prerequisite or call it a confirmed SDK fix.

Record removal (doff) separately from folding: do not assume both end the stream on every model or
firmware. DAT 1.0.0 QA on Meta Ray-Ban Display observed continued streaming after removal and
successful terminal cleanup after folding. Preserve repeated failures alongside passing attempts;
one successful background/lock cycle does not clear an intermittent session termination.

## Reference-clone history divergence

If preflight cannot fast-forward a reference clone, stop and inspect **both** clones
with `git status --short --branch`, `git log --left-right HEAD...@{upstream}` and
`git reflog`. Upstream can replace a release commit; a local ahead count does not
by itself prove local authored work. Report all affected clones together. After
explicit maintainer authorization, preserve each old HEAD on a backup branch before
aligning a clean clone with upstream, then rerun preflight. Never auto-reset or
stash a dirty reference clone.
