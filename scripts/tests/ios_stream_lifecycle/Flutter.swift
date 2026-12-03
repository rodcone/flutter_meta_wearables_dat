// Host-only channel types. Production AudioFrameStreamHandler.swift is compiled
// unchanged against this module; no DAT SDK or Flutter engine is loaded here.
import Foundation

public typealias FlutterEventSink = (Any?) -> Void

public class FlutterError: NSObject {
  public let code: String
  public let message: String?

  public init(code: String, message: String?, details: Any?) {
    self.code = code
    self.message = message
  }
}

public let FlutterEndOfEventStream = NSObject()

public final class FlutterMethodChannel {
  public init() {}
  public typealias Handler = (Any, @escaping (Any?) -> Void) -> Void
  public private(set) var handler: Handler?
  public func setMethodCallHandler(_ handler: @escaping Handler) { self.handler = handler }
}

public final class FlutterEventChannel {
  public init() {}
  public private(set) var handler: FlutterStreamHandler?
  public func setStreamHandler(_ handler: FlutterStreamHandler) { self.handler = handler }
}

public protocol FlutterStreamHandler {
  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError?
  func onCancel(withArguments arguments: Any?) -> FlutterError?
}

public final class FlutterStandardTypedData: NSObject {
  public let data: Data

  public init(bytes: Data) {
    data = bytes
  }
}
