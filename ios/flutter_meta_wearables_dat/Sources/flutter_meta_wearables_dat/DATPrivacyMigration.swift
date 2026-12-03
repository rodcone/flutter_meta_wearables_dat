import CoreFoundation
import Flutter
import Foundation

/// Shared with the mock plugin because either Flutter registrar may run first.
public enum DATPrivacyMigration {
  /// Install only error handlers when starting DAT would undo a host's crash-reporting opt-out.
  public static func blockIfRequired(
    on channel: FlutterMethodChannel,
    eventChannels: [FlutterEventChannel] = []
  ) -> Bool {
    guard requiresMigration(Bundle.main.infoDictionary) else { return false }
    let error = FlutterError(
      code: "DAT_PRIVACY_MIGRATION_REQUIRED",
      message: "DAT was not started. In Info.plist, set MWDAT > Analytics > OptOut to Boolean YES to keep crash reporting disabled, remove the obsolete MWDAT > CrashReporting > OptOut key, and rebuild. This also disables DAT analytics.",
      details: nil
    )
    channel.setMethodCallHandler { _, result in result(error) }
    let handler = MigrationStreamHandler(error)
    for channel in eventChannels {
      channel.setStreamHandler(handler)
    }
    return true
  }

  static func requiresMigration(_ info: [String: Any]?) -> Bool {
    guard let dat = info?["MWDAT"] as? [String: Any],
          let crash = dat["CrashReporting"] as? [String: Any],
          crash["OptOut"] as? Bool == true else { return false }
    guard let analytics = dat["Analytics"] as? [String: Any],
          let optOut = analytics["OptOut"] as? NSNumber,
          CFGetTypeID(optOut) == CFBooleanGetTypeID() else { return true }
    return !optOut.boolValue
  }
}

private final class MigrationStreamHandler: NSObject, FlutterStreamHandler {
  let error: FlutterError

  init(_ error: FlutterError) {
    self.error = error
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    // Returning an activation error would only log to FlutterError. Deliver an
    // error event to the actual StreamSubscription, then close it.
    events(error)
    events(FlutterEndOfEventStream)
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? { nil }
}
