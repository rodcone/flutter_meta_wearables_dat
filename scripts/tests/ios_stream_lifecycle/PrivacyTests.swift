import Flutter
import Foundation

@main
struct PrivacyTests {
  static func main() {
    func blocked(legacy: Any?, combined: Any?) -> Bool {
      let crash = legacy.map { ["OptOut": $0] } ?? [:]
      let analytics = combined.map { ["OptOut": $0] } ?? [:]
      return DATPrivacyMigration.requiresMigration(["MWDAT": ["CrashReporting": crash, "Analytics": analytics]])
    }

    precondition(!DATPrivacyMigration.requiresMigration(nil))
    for value: Any? in [nil, false, "YES", 1, true] {
      precondition(!blocked(legacy: nil, combined: value))
      precondition(!blocked(legacy: false, combined: value))
    }
    for value: Any? in [nil, false, "YES", 1] {
      precondition(blocked(legacy: true, combined: value))
    }
    precondition(!blocked(legacy: true, combined: true))

    // This executable carries a real host Info.plist with only the legacy opt-out.
    for eventChannels in [[], [FlutterEventChannel(), FlutterEventChannel()]] {
      let method = FlutterMethodChannel()
      precondition(DATPrivacyMigration.blockIfRequired(on: method, eventChannels: eventChannels))
      var reply: FlutterError?
      method.handler?("any DAT call") { reply = $0 as? FlutterError }
      precondition(reply?.code == "DAT_PRIVACY_MIGRATION_REQUIRED")
      precondition(reply?.message?.contains("Analytics > OptOut") == true)
      for eventChannel in eventChannels {
        var events: [Any?] = []
        let activationError = eventChannel.handler?.onListen(withArguments: nil) { events.append($0) }
        precondition(activationError == nil && events.count == 2)
        precondition((events[0] as? FlutterError)?.code == reply?.code)
        precondition(events[1] as? NSObject === FlutterEndOfEventStream)
      }
    }
    print("Privacy migration: legacy, migrated and malformed settings, method errors and terminal event errors passed")
  }
}
