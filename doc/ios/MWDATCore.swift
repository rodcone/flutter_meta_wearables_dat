// ⚠️ Reference snapshot of the DAT public API — may lag the vendored binaries.
// Authoritative source: the vendored `.swiftinterface` under
// ios/flutter_meta_wearables_dat/Frameworks/MWDATCore.xcframework/.../*.swiftinterface
import CoreBluetooth
import CryptoKit
import Darwin
import Foundation
import MachO
import UIKit

/// Errors raised while preparing the Airship transport for standalone photo capture.
public enum AirshipError : Int, Error, Sendable {

    case setupError

    case unknownError

    /// Retrieve the localized description for this error.
    public var localizedDescription: String { get }

    /// Creates a new instance with the specified raw value.
    ///
    /// If there is no value of the type that corresponds with the specified raw
    /// value, this initializer returns `nil`. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     print(PaperSize(rawValue: "Legal"))
    ///     // Prints "Optional(PaperSize.Legal)"
    ///
    ///     print(PaperSize(rawValue: "Tabloid"))
    ///     // Prints "nil"
    ///
    /// - Parameter rawValue: The raw value to use for the new instance.
    public init?(rawValue: Int)

    /// The raw type that can be used to represent all values of the conforming
    /// type.
    ///
    /// Every distinct value of the conforming type has a corresponding unique
    /// value of the `RawValue` type, but there may be values of the `RawValue`
    /// type that don't have a corresponding value of the conforming type.
    public typealias RawValue = Int

    /// The corresponding value of the raw type.
    ///
    /// A new instance initialized with `rawValue` will be equivalent to this
    /// instance. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     let selectedSize = PaperSize.Letter
    ///     print(selectedSize.rawValue)
    ///     // Prints "Letter"
    ///
    ///     print(selectedSize == PaperSize(rawValue: selectedSize.rawValue)!)
    ///     // Prints "true"
    public var rawValue: Int { get }
}

extension AirshipError : Equatable {
}

extension AirshipError : Hashable {
}

extension AirshipError : RawRepresentable {
}

/// Metadata and local delivery state for a file received through the Airship transport.
public struct AirshipFileRecord : Sendable {

    public let uuid: UUID

    public let name: String

    public let size: UInt64

    public let bytesReceived: UInt64?

    public let status: MWDATCore.AirshipTransferStatus

    public let error: (any Error)?

    public let path: URL?

    public init(uuid: UUID, name: String, size: UInt64, status: MWDATCore.AirshipTransferStatus, error: (any Error)?, path: URL?, bytesReceived: UInt64? = nil)
}

/// Manages the Airship receiver used by standalone photo capture for one or more device scopes.
///
/// Most applications should use `Camera.photo` instead of interacting with this transport object
/// directly.
final public class AirshipSession : Sendable {

    final public var fileRecordPublisher: any MWDATCore.Announcer<MWDATCore.AirshipFileRecord> { get }

    public convenience init()

    final public func start(scopeUUID: UUID, namespace: String = "ACDCAirship") throws(MWDATCore.AirshipError)

    final public func stop(scopeUUID: UUID)

    @objc deinit
}

/// The lifecycle state of a photo transfer received through the Airship transport.
public enum AirshipTransferStatus : Sendable {

    case inProgress

    case stopped

    case completed

    /// Returns a Boolean value indicating whether two values are equal.
    ///
    /// Equality is the inverse of inequality. For any values `a` and `b`,
    /// `a == b` implies that `a != b` is `false`.
    ///
    /// - Parameters:
    ///   - lhs: A value to compare.
    ///   - rhs: Another value to compare.
    public static func == (a: MWDATCore.AirshipTransferStatus, b: MWDATCore.AirshipTransferStatus) -> Bool

    /// Hashes the essential components of this value by feeding them into the
    /// given hasher.
    ///
    /// Implement this method to conform to the `Hashable` protocol. The
    /// components used for hashing must be the same as the components compared
    /// in your type's `==` operator implementation. Call `hasher.combine(_:)`
    /// with each of these components.
    ///
    /// - Important: In your implementation of `hash(into:)`,
    ///   don't call `finalize()` on the `hasher` instance provided,
    ///   or replace it with a different instance.
    ///   Doing so may become a compile-time error in the future.
    ///
    /// - Parameter hasher: The hasher to use when combining the components
    ///   of this instance.
    public func hash(into hasher: inout Hasher)

    /// The hash value.
    ///
    /// Hash values are not guaranteed to be equal across different executions of
    /// your program. Do not save hash values to use during a future execution.
    ///
    /// - Important: `hashValue` is deprecated as a `Hashable` requirement. To
    ///   conform to `Hashable`, implement the `hash(into:)` requirement instead.
    ///   The compiler provides an implementation for `hashValue` for you.
    public var hashValue: Int { get }
}

extension AirshipTransferStatus : Equatable {
}

extension AirshipTransferStatus : Hashable {
}

/// A protocol for objects that can announce events to registered listeners.
public protocol Announcer<T> {

    associatedtype T : Sendable

    /// Registers a listener for events of type T.
    /// - Parameter listener: The callback to execute when an event occurs.
    /// - Returns: A token that can be used to cancel the listener.
    func listen(_ listener: @escaping @Sendable (Self.T) -> Void) -> any MWDATCore.AnyListenerToken
}

/// A type-erased wrapper for any AsyncSequence with a specific Element type.
/// This allows working with different AsyncSequence implementations through a common interface.
public struct AnyAsyncSequence<Element> : AsyncSequence, Sendable {

    /// Creates a type-erased async sequence that wraps the provided sequence.
    /// - Parameter sequence: The async sequence to wrap.
    public init<S>(_ sequence: S) where Element == S.Element, S : Sendable, S : AsyncSequence

    /// Creates an iterator that iterates over the elements of the sequence.
    /// - Returns: A type-erased iterator over the elements of the sequence.
    public func makeAsyncIterator() -> MWDATCore.AnyAsyncSequence<Element>.AnyAsyncIterator

    /// A type-erased async iterator that wraps any iterator with the same Element type.
    public struct AnyAsyncIterator : AsyncIteratorProtocol {

        /// Advances to the next element and returns it, or nil if no next element exists.
        /// - Returns: The next element, if it exists; otherwise, nil.
        /// - Throws: Any error encountered while advancing to the next element.
        public mutating func next() async -> Element?

        /// The type of failure produced by iteration.
        @available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
        public typealias __AsyncIteratorProtocol_Failure = Never
    }

    /// The type of asynchronous iterator that produces elements of this
    /// asynchronous sequence.
    public typealias AsyncIterator = MWDATCore.AnyAsyncSequence<Element>.AnyAsyncIterator

    /// The type of errors produced when iteration over the sequence fails.
    @available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
    public typealias __AsyncSequence_Failure = Never
}

/// A token that can be used to cancel a listener subscription.
/// When the token is no longer referenced, the listener is automatically canceled.
public protocol AnyListenerToken : Sendable {

    /// Cancels the listener subscription asynchronously.
    func cancel() async
}

extension AnyListenerToken {

    /// Stores the token in a bag that shares its lifecycle.
    public func store(in bag: MWDATCore.ListenerTokenBag)
}

/// A device selector that automatically selects the best available device.
/// Selects the first connected device from the devices list, falling back to the first device if none are connected.
final public class AutoDeviceSelector : MWDATCore.DeviceSelector {

    /// The currently active device identifier.
    final public var activeDevice: MWDATCore.DeviceIdentifier? { get }

    /// Creates a stream of active device changes that updates whenever the device list changes.
    final public func activeDeviceStream() -> MWDATCore.AnyAsyncSequence<MWDATCore.DeviceIdentifier?>

    /// Creates an auto device selector that monitors the given wearables interface for device changes.
    /// - Parameters:
    ///   - wearables: The wearables interface to monitor for available devices.
    ///   - filter: An optional closure to apply additional filtering beyond connected and compatible.
    ///     Return `true` to include a device, `false` to exclude it.
    public init(wearables: any MWDATCore.WearablesInterface, filter: MWDATCore.DeviceFilter? = nil)

    @objc deinit
}

/// Represents the state of a capability attached to a ``DeviceSession``.
@frozen public enum CapabilityState : Sendable {

    /// The capability is active and usable.
    case active

    /// The capability has been stopped.
    case stopped

    /// Returns a Boolean value indicating whether two values are equal.
    ///
    /// Equality is the inverse of inequality. For any values `a` and `b`,
    /// `a == b` implies that `a != b` is `false`.
    ///
    /// - Parameters:
    ///   - lhs: A value to compare.
    ///   - rhs: Another value to compare.
    public static func == (a: MWDATCore.CapabilityState, b: MWDATCore.CapabilityState) -> Bool

    /// Hashes the essential components of this value by feeding them into the
    /// given hasher.
    ///
    /// Implement this method to conform to the `Hashable` protocol. The
    /// components used for hashing must be the same as the components compared
    /// in your type's `==` operator implementation. Call `hasher.combine(_:)`
    /// with each of these components.
    ///
    /// - Important: In your implementation of `hash(into:)`,
    ///   don't call `finalize()` on the `hasher` instance provided,
    ///   or replace it with a different instance.
    ///   Doing so may become a compile-time error in the future.
    ///
    /// - Parameter hasher: The hasher to use when combining the components
    ///   of this instance.
    public func hash(into hasher: inout Hasher)

    /// The hash value.
    ///
    /// Hash values are not guaranteed to be equal across different executions of
    /// your program. Do not save hash values to use during a future execution.
    ///
    /// - Important: `hashValue` is deprecated as a `Hashable` requirement. To
    ///   conform to `Hashable`, implement the `hash(into:)` requirement instead.
    ///   The compiler provides an implementation for `hashValue` for you.
    public var hashValue: Int { get }
}

extension CapabilityState : Equatable {
}

extension CapabilityState : Hashable {
}

extension CapabilityState : BitwiseCopyable {
}

/// Represents whether the glasses battery is charging.
///
/// Reported by the connected device and surfaced on ``Device`` alongside
/// ``Device/batteryLevel``.
@frozen public enum ChargingState : Sendable, Equatable {

    /// The charging state is unknown or has not been reported.
    case unknown

    /// The battery is charging.
    case charging

    /// The battery is not charging.
    case notCharging

    /// Returns a Boolean value indicating whether two values are equal.
    ///
    /// Equality is the inverse of inequality. For any values `a` and `b`,
    /// `a == b` implies that `a != b` is `false`.
    ///
    /// - Parameters:
    ///   - lhs: A value to compare.
    ///   - rhs: Another value to compare.
    public static func == (a: MWDATCore.ChargingState, b: MWDATCore.ChargingState) -> Bool

    /// Hashes the essential components of this value by feeding them into the
    /// given hasher.
    ///
    /// Implement this method to conform to the `Hashable` protocol. The
    /// components used for hashing must be the same as the components compared
    /// in your type's `==` operator implementation. Call `hasher.combine(_:)`
    /// with each of these components.
    ///
    /// - Important: In your implementation of `hash(into:)`,
    ///   don't call `finalize()` on the `hasher` instance provided,
    ///   or replace it with a different instance.
    ///   Doing so may become a compile-time error in the future.
    ///
    /// - Parameter hasher: The hasher to use when combining the components
    ///   of this instance.
    public func hash(into hasher: inout Hasher)

    /// The hash value.
    ///
    /// Hash values are not guaranteed to be equal across different executions of
    /// your program. Do not save hash values to use during a future execution.
    ///
    /// - Important: `hashValue` is deprecated as a `Hashable` requirement. To
    ///   conform to `Hashable`, implement the `hash(into:)` requirement instead.
    ///   The compiler provides an implementation for `hashValue` for you.
    public var hashValue: Int { get }
}

extension ChargingState : Hashable {
}

extension ChargingState : BitwiseCopyable {
}

/// Indicates the compatibility status between AI glasses and the Wearables Device Access Toolkit.
///
/// This status reflects whether the device version is compatible with the
/// currently installed Wearables Device Access Toolkit version, and whether any updates are required.
public enum Compatibility : CaseIterable, Sendable {

    /// Unknown compatibility status.
    ///
    /// Treat as incompatible. This typically occurs when the device is disconnected
    /// or the version is unavailable.
    case undefined

    /// Device is fully compatible with the current Wearables Device Access Toolkit version.
    ///
    /// All features are available and no updates are required.
    case compatible

    /// Device is outdated and requires an update.
    ///
    /// The device should be updated to the latest version to work properly
    /// with this Wearables Device Access Toolkit. Some features may be unavailable until the update is complete.
    case deviceUpdateRequired

    /// Wearables Device Access Toolkit version is outdated and requires an update.
    ///
    /// The app should be updated to a newer version to work with this device's
    /// version. Some features may be unavailable until the update is complete.
    case sdkUpdateRequired

    /// Provides a description of the compatibility status.
    public var displayString: String { get }

    /// Returns a Boolean value indicating whether two values are equal.
    ///
    /// Equality is the inverse of inequality. For any values `a` and `b`,
    /// `a == b` implies that `a != b` is `false`.
    ///
    /// - Parameters:
    ///   - lhs: A value to compare.
    ///   - rhs: Another value to compare.
    public static func == (a: MWDATCore.Compatibility, b: MWDATCore.Compatibility) -> Bool

    /// A type that can represent a collection of all values of this type.
    public typealias AllCases = [MWDATCore.Compatibility]

    /// A collection of all values of this type.
    nonisolated public static var allCases: [MWDATCore.Compatibility] { get }

    /// Hashes the essential components of this value by feeding them into the
    /// given hasher.
    ///
    /// Implement this method to conform to the `Hashable` protocol. The
    /// components used for hashing must be the same as the components compared
    /// in your type's `==` operator implementation. Call `hasher.combine(_:)`
    /// with each of these components.
    ///
    /// - Important: In your implementation of `hash(into:)`,
    ///   don't call `finalize()` on the `hasher` instance provided,
    ///   or replace it with a different instance.
    ///   Doing so may become a compile-time error in the future.
    ///
    /// - Parameter hasher: The hasher to use when combining the components
    ///   of this instance.
    public func hash(into hasher: inout Hasher)

    /// The hash value.
    ///
    /// Hash values are not guaranteed to be equal across different executions of
    /// your program. Do not save hash values to use during a future execution.
    ///
    /// - Important: `hashValue` is deprecated as a `Hashable` requirement. To
    ///   conform to `Hashable`, implement the `hash(into:)` requirement instead.
    ///   The compiler provides an implementation for `hashValue` for you.
    public var hashValue: Int { get }
}

extension Compatibility : Equatable {
}

extension Compatibility : Hashable {
}

/// Base protocol for all DAT SDK error types.
///
/// All public error types in the SDK should conform to this protocol, providing
/// a consistent contract for error handling and analytics.
///
/// Conforming types **must** implement ``description`` to provide a
/// human-readable error message. This is enforced at compile time — the compiler
/// will emit an error if a conforming type does not provide it.
///
/// > Important: Conforming types **must not** also adopt
/// > `CustomStringConvertible`. The SDK uses runtime reflection (via
/// > `String(describing:)`) on enum cases without associated values to
/// > extract the case name for analytics. Adopting `CustomStringConvertible`
/// > would cause `String(describing:)` to return the custom description
/// > (e.g. `"Operation timed out"`) instead of the case name (e.g. `"timeout"`),
/// > silently producing incorrect analytics. The `description` requirement on
/// > this protocol already provides the same human-readable message without
/// > breaking case name extraction, so a separate `CustomStringConvertible`
/// > conformance is unnecessary.
///
/// ## Example
///
/// ```swift
/// public enum MyError: DatError, Equatable {
///   case somethingFailed
///
///   public var description: String {
///     switch self {
///     case .somethingFailed:
///       return "Something failed"
///     }
///   }
/// }
/// ```
public protocol DatError : LocalizedError {

    /// A human-readable description of the error suitable for logging, debugging,
    /// and display to developers. This should return the English version of the error.
    var description: String { get }
}

extension DatError {

    /// A localized message describing what error occurred.
    public var errorDescription: String? { get }
}

/// AI glasses accessible through the Wearables Device Access Toolkit.
final public class Device : Sendable {

    /// The unique identifier for this device.
    final public let identifier: MWDATCore.DeviceIdentifier

    /// The human-readable device name, or empty string if unavailable.
    final public var name: String { get }

    /// This UUID is persisted across app launches and used for Airship scope registration.
    /// Note: This differs from `identifier` which comes from the server manifest.
    final public var deviceUUID: UUID { get }

    /// Returns the device name if available, otherwise returns the device identifier.
    /// This provides a fallback for display purposes when the device name is not set.
    /// - Returns: The device name or identifier as a fallback.
    final public func nameOrId() -> String

    /// The current connection state of the device.
    final public var linkState: MWDATCore.LinkState { get }

    /// The battery charge level, from 0 to 100, or `nil` if it has not been reported.
    ///
    /// Populated from the connected device's state. Observe ``addDeviceStateListener(_:)`` for changes.
    final public var batteryLevel: Int? { get }

    /// Whether the device battery is charging.
    final public var chargingState: MWDATCore.ChargingState { get }

    /// Whether the glasses are being worn.
    final public var donState: MWDATCore.DonState { get }

    /// Whether the glasses arms are open or folded.
    final public var hingeState: MWDATCore.HingeState { get }

    /// The current thermal level of the device.
    final public var thermalLevel: MWDATCore.ThermalLevel { get }

    /// Adds a listener that fires immediately with the current ``DeviceState`` and again whenever the
    /// device's state changes — battery, charging, don/doff, hinge, or thermal. Each callback receives
    /// an immutable ``DeviceState`` snapshot. To observe raw connection transitions, use
    /// ``addLinkStateListener(_:)``.
    /// - Parameter listener: The callback to execute with the updated device state.
    /// - Returns: A token that can be used to cancel the listener.
    final public func addDeviceStateListener(_ listener: @escaping @Sendable (MWDATCore.DeviceState) -> Void) -> any MWDATCore.AnyListenerToken

    /// Adds a listener to receive notifications when the device's link state changes.
    /// - Parameter listener: The callback to execute when the link state changes.
    /// - Returns: A token that can be used to cancel the listener.
    final public func addLinkStateListener(_ listener: @escaping @Sendable (MWDATCore.LinkState) -> Void) -> any MWDATCore.AnyListenerToken

    /// Adds a listener to receive notifications when the device's compatibility changes.
    /// - Parameter listener: The callback to execute when the compatibility changes.
    /// - Returns: A token that can be used to cancel the listener.
    final public func addCompatibilityListener(_ listener: @escaping @Sendable (MWDATCore.Compatibility) -> Void) -> any MWDATCore.AnyListenerToken

    /// Returns the type of this device (e.g., Ray-Ban Meta).
    /// - Returns: The device type identifier.
    final public func deviceType() -> MWDATCore.DeviceType

    /// Returns true if the version of this device is compatible with the Wearables Device Access Toolkit.
    final public func compatibility() -> MWDATCore.Compatibility

    /// Returns whether this device has a built-in display.
    /// - Returns: `true` if the device type supports a display, `false` otherwise.
    final public func supportsDisplay() -> Bool

    @objc deinit
}

/// A closure that filters devices during auto-selection.
/// Return `true` to include the device, `false` to exclude it.
public typealias DeviceFilter = @Sendable (MWDATCore.Device) -> Bool

/// A unique identifier for a Meta Wearables device.
public typealias DeviceIdentifier = String

/// Protocol for selecting which device should be used for operations.
/// Device selectors determine which available device should receive commands or stream data.
public protocol DeviceSelector : Sendable {

    /// The currently active device identifier, if any.
    var activeDevice: MWDATCore.DeviceIdentifier? { get }

    /// Creates a stream of active device changes.
    func activeDeviceStream() -> MWDATCore.AnyAsyncSequence<MWDATCore.DeviceIdentifier?>
}

/// A session representing a connection to a specific wearable device.
///
/// `DeviceSession` manages the lifecycle of a connection to a device and serves as the
/// parent for capabilities (e.g., streaming, display). Create sessions via
/// ``WearablesInterface/createSession(deviceSelector:)``.
///
/// ## Lifecycle
/// 1. Create via `Wearables.shared.createSession(deviceSelector:)`
/// 2. Observe ``statePublisher`` or ``stateStream()`` for state changes
/// 3. Call ``start()`` to connect
/// 4. Attach capabilities (e.g., `addCamera()`)
/// 5. Optionally call ``pause()`` and ``resume()`` to temporarily suspend the session
/// 6. Call ``stop()`` to disconnect (cascades to all attached capabilities)
///
/// Sessions are not reusable — after a session reaches ``DeviceSessionState/stopped``,
/// create a new session via the factory.
final public class DeviceSession : Sendable {

    /// The identifier of the device this session is connected to.
    final public let deviceId: MWDATCore.DeviceIdentifier

    /// An announcer that emits ``DeviceSessionState`` changes.
    final public var statePublisher: any MWDATCore.Announcer<MWDATCore.DeviceSessionState> { get }

    /// An announcer that emits ``DeviceSessionError`` events.
    final public var errorPublisher: any MWDATCore.Announcer<MWDATCore.DeviceSessionError> { get }

    /// The current state of this session.
    final public var state: MWDATCore.DeviceSessionState { get }

    /// The live ``Device`` this session is bound to, or `nil` if the device is no longer known to the
    /// SDK (e.g. it was unpaired). The returned device reflects the device's current state; observe
    /// ``Device/addDeviceStateListener(_:)`` for battery / charging / don / hinge / thermal changes. Mirrors
    /// Android's `DeviceSession.deviceInfo`.
    ///
    /// Each access returns a fresh lightweight wrapper over the same underlying device, so don't rely
    /// on reference identity across accesses. Observation lifetime is governed by the token returned
    /// from ``Device/addDeviceStateListener(_:)`` (the listener is held by the underlying device), not
    /// by the wrapper's lifetime.
    final public var device: MWDATCore.Device? { get }

    @objc deinit

    /// Starts the session, connecting to the device.
    ///
    /// Validates that the device is available, compatible, and connected before transitioning
    /// to ``DeviceSessionState/starting``. If validation fails, the session stays in
    /// ``DeviceSessionState/idle`` and the error is thrown, allowing the caller to retry later.
    ///
    /// - Throws: ``DeviceSessionError/noEligibleDevice`` if the device is unavailable, incompatible, or disconnected.
    /// - Throws: ``DeviceSessionError/sessionAlreadyStopped`` if the session has already been stopped.
    final public func start() throws(MWDATCore.DeviceSessionError)

    /// Pauses the active session, temporarily suspending device interactions.
    ///
    /// This is a sync fire-and-forget call. Observe ``statePublisher`` or ``stateStream()``
    /// for the transition from ``DeviceSessionState/started`` to ``DeviceSessionState/paused``.
    /// Calling pause on a session that is not in ``DeviceSessionState/started`` is a no-op.
    ///
    /// The state changes only when the device confirms the request, not when this method returns.
    /// Wait until the state is ``DeviceSessionState/paused`` before calling ``resume()``; a
    /// ``resume()`` call made before that transition is observed is ignored.
    ///
    /// - SeeAlso: ``resume()`` to resume a paused session.
    final public func pause()

    /// Resumes a previously paused session, restoring device interactions.
    ///
    /// This is a sync fire-and-forget call. Observe ``statePublisher`` or ``stateStream()``
    /// for the transition from ``DeviceSessionState/paused`` to ``DeviceSessionState/started``.
    /// Calling resume on a session that is not in ``DeviceSessionState/paused`` is a no-op.
    ///
    /// The state changes only when the device confirms the request, not when this method returns.
    /// Wait until the state is ``DeviceSessionState/started`` before calling ``pause()`` again; a
    /// ``pause()`` call made before that transition is observed is ignored.
    ///
    /// - SeeAlso: ``pause()`` to pause an active session.
    final public func resume()

    /// Stops the session, disconnecting from the device and cascading stop to all attached capabilities.
    ///
    /// This is a sync fire-and-forget call. Observe ``statePublisher`` or ``stateStream()``
    /// for the transition to ``DeviceSessionState/stopped``. Calling stop on an already
    /// stopped or stopping session is a no-op.
    final public func stop()

    /// Creates an ``AsyncStream`` for observing session state changes.
    ///
    /// Create the stream before calling ``start()`` to avoid missing the initial state transitions.
    /// The stream finishes when the session reaches ``DeviceSessionState/stopped`` (delivered right
    /// after the terminal `.stopped` value), so a `for await` loop over it ends on its own once the
    /// session stops. A stream created after the session has already stopped finishes immediately.
    final public func stateStream() -> AsyncStream<MWDATCore.DeviceSessionState>

    /// Creates an ``AsyncStream`` for observing session errors.
    ///
    /// The stream finishes when the session reaches ``DeviceSessionState/stopped``.
    /// A stream created after the session has already stopped finishes immediately.
    final public func errorStream() -> AsyncStream<MWDATCore.DeviceSessionError>
}

/// Errors that can occur during ``DeviceSession`` operations.
public enum DeviceSessionError : MWDATCore.DatError, Equatable {

    /// No device is available (not connected, powered off, or incompatible).
    case noEligibleDevice

    /// An operation was attempted on a session that has already stopped.
    case sessionAlreadyStopped

    /// A non-stopped session already exists for this device.
    case sessionAlreadyExists

    /// The operation was called on a session that is still idle (not yet started).
    case sessionIdle

    /// A capability of the same type is already attached to the session.
    case capabilityAlreadyActive

    /// No capability of the given type is attached to the session.
    case capabilityNotFound

    /// An unexpected error occurred.
    case unexpectedError(description: String)

    /// The device thermal state has reached a critical level.
    case thermalCritical

    /// The device thermal state has reached an emergency level and the device is shutting down.
    case thermalEmergency

    /// The device has entered peak power shutdown.
    case peakPowerShutdown

    /// The device battery has reached a critically low level.
    case batteryCritical

    /// The app on the glasses needs an update before a session can start. Call
    /// ``WearablesInterface/openDATGlassesAppUpdate()`` to open the appropriate update screen in the
    /// Meta AI app. After the user completes the update, create a new session with
    /// ``WearablesInterface/createSession(deviceSelector:)`` and call ``DeviceSession/start()``.
    case datAppOnTheGlassesUpdateRequired

    /// The companion component on the glasses is unavailable.
    case dwaUnavailable

    /// The app uses an SDK version that is no longer supported by the glasses firmware.
    case insufficientSDKVersion

    /// The app and glasses use versions outside the recommended compatibility range. Your app may show a rate-limited suggestion to update the app, but should otherwise continue normally.
    case dwaOutOfStuRange

    /// The app is not registered with Meta AI.
    case notRegistered

    /// A description of the error for debugging and logging.
    public var description: String { get }

    /// A localized message describing what error occurred.
    public var errorDescription: String? { get }

    /// Returns a Boolean value indicating whether two values are equal.
    ///
    /// Equality is the inverse of inequality. For any values `a` and `b`,
    /// `a == b` implies that `a != b` is `false`.
    ///
    /// - Parameters:
    ///   - lhs: A value to compare.
    ///   - rhs: Another value to compare.
    public static func == (a: MWDATCore.DeviceSessionError, b: MWDATCore.DeviceSessionError) -> Bool
}

/// Represents the current state of a ``DeviceSession``.
@frozen public enum DeviceSessionState : Equatable, Sendable {

    /// The session has been created but ``DeviceSession/start()`` has not been called yet.
    case idle

    /// The session is connecting to the device.
    case starting

    /// The session is connected and active.
    case started

    /// The session is temporarily paused, either by ``DeviceSession/pause()`` or by the device
    /// (e.g. a touchpad tap). Call ``DeviceSession/resume()`` to return to ``started``.
    case paused

    /// The session is stopping and cleaning up resources.
    case stopping

    /// The session has ended. A new session must be created via ``WearablesInterface/createSession(deviceSelector:)``.
    case stopped

    /// Provides a human-readable description of the session state.
    public var description: String { get }

    /// Returns a Boolean value indicating whether two values are equal.
    ///
    /// Equality is the inverse of inequality. For any values `a` and `b`,
    /// `a == b` implies that `a != b` is `false`.
    ///
    /// - Parameters:
    ///   - lhs: A value to compare.
    ///   - rhs: Another value to compare.
    public static func == (a: MWDATCore.DeviceSessionState, b: MWDATCore.DeviceSessionState) -> Bool

    /// Hashes the essential components of this value by feeding them into the
    /// given hasher.
    ///
    /// Implement this method to conform to the `Hashable` protocol. The
    /// components used for hashing must be the same as the components compared
    /// in your type's `==` operator implementation. Call `hasher.combine(_:)`
    /// with each of these components.
    ///
    /// - Important: In your implementation of `hash(into:)`,
    ///   don't call `finalize()` on the `hasher` instance provided,
    ///   or replace it with a different instance.
    ///   Doing so may become a compile-time error in the future.
    ///
    /// - Parameter hasher: The hasher to use when combining the components
    ///   of this instance.
    public func hash(into hasher: inout Hasher)

    /// The hash value.
    ///
    /// Hash values are not guaranteed to be equal across different executions of
    /// your program. Do not save hash values to use during a future execution.
    ///
    /// - Important: `hashValue` is deprecated as a `Hashable` requirement. To
    ///   conform to `Hashable`, implement the `hash(into:)` requirement instead.
    ///   The compiler provides an implementation for `hashValue` for you.
    public var hashValue: Int { get }
}

extension DeviceSessionState : Hashable {
}

extension DeviceSessionState : BitwiseCopyable {
}

/// A snapshot of a connected device's state.
///
/// Delivered by ``Device/addDeviceStateListener(_:)`` immediately and again on every change. Each
/// value captures the device's link state, compatibility, battery, charging, don/doff, hinge, and
/// thermal state at the time of the callback.
public struct DeviceState : Sendable, Equatable {

    /// Whether the device is connected, connecting, or disconnected.
    public var linkState: MWDATCore.LinkState

    /// Whether the device's firmware is compatible with this SDK.
    public var compatibility: MWDATCore.Compatibility

    /// The battery charge level, from 0 to 100, or `nil` if it has not been reported.
    public var batteryLevel: Int?

    /// Whether the device battery is charging.
    public var chargingState: MWDATCore.ChargingState

    /// Whether the glasses are being worn (donned) or not (doffed).
    public var donState: MWDATCore.DonState

    /// Whether the glasses arms (hinge) are open or folded closed.
    public var hingeState: MWDATCore.HingeState

    /// The current thermal level of the device.
    public var thermalLevel: MWDATCore.ThermalLevel

    /// Creates a new device state.
    public init(linkState: MWDATCore.LinkState = .disconnected, compatibility: MWDATCore.Compatibility = .undefined, batteryLevel: Int? = nil, chargingState: MWDATCore.ChargingState = .unknown, donState: MWDATCore.DonState = .unknown, hingeState: MWDATCore.HingeState = .unknown, thermalLevel: MWDATCore.ThermalLevel = .unknown)

    /// Returns a Boolean value indicating whether two values are equal.
    ///
    /// Equality is the inverse of inequality. For any values `a` and `b`,
    /// `a == b` implies that `a != b` is `false`.
    ///
    /// - Parameters:
    ///   - lhs: A value to compare.
    ///   - rhs: Another value to compare.
    public static func == (a: MWDATCore.DeviceState, b: MWDATCore.DeviceState) -> Bool
}

/// Represents the types of Meta Wearables devices supported by the Wearables Device Access Toolkit.
///
/// Each device type corresponds to a specific Meta Wearables hardware variant with distinct
/// capabilities and features.
public enum DeviceType : String, CaseIterable, Sendable {

    /// Unknown or invalid device type
    case unknown

    /// Ray-Ban Meta
    case rayBanMeta

    /// Oakley Meta HSTN
    case oakleyMetaHSTN

    /// Oakley Meta Vanguard
    case oakleyMetaVanguard

    /// Meta Ray-Ban Display
    case metaRayBanDisplay

    /// Ray-Ban Meta Optics
    case rayBanMetaOptics

    /// Meta Glasses
    case metaGlasses

    /// Creates a new instance with the specified raw value.
    ///
    /// If there is no value of the type that corresponds with the specified raw
    /// value, this initializer returns `nil`. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     print(PaperSize(rawValue: "Legal"))
    ///     // Prints "Optional(PaperSize.Legal)"
    ///
    ///     print(PaperSize(rawValue: "Tabloid"))
    ///     // Prints "nil"
    ///
    /// - Parameter rawValue: The raw value to use for the new instance.
    public init?(rawValue: String)

    /// A type that can represent a collection of all values of this type.
    public typealias AllCases = [MWDATCore.DeviceType]

    /// The raw type that can be used to represent all values of the conforming
    /// type.
    ///
    /// Every distinct value of the conforming type has a corresponding unique
    /// value of the `RawValue` type, but there may be values of the `RawValue`
    /// type that don't have a corresponding value of the conforming type.
    public typealias RawValue = String

    /// A collection of all values of this type.
    nonisolated public static var allCases: [MWDATCore.DeviceType] { get }

    /// The corresponding value of the raw type.
    ///
    /// A new instance initialized with `rawValue` will be equivalent to this
    /// instance. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     let selectedSize = PaperSize.Letter
    ///     print(selectedSize.rawValue)
    ///     // Prints "Letter"
    ///
    ///     print(selectedSize == PaperSize(rawValue: selectedSize.rawValue)!)
    ///     // Prints "true"
    public var rawValue: String { get }
}

extension DeviceType {

    /// Returns whether this device type has a built-in display.
    public var supportsDisplay: Bool { get }
}

extension DeviceType : Equatable {
}

extension DeviceType : Hashable {
}

extension DeviceType : RawRepresentable {
}

/// Represents whether the glasses are currently being worn (donned) or not (doffed).
///
/// Reported by the connected device and surfaced on ``Device``. Use it to react to the
/// user putting the glasses on or taking them off.
@frozen public enum DonState : Sendable, Equatable {

    /// The don state is unknown or has not been reported.
    case unknown

    /// The glasses are not being worn.
    case doffed

    /// The glasses are being worn.
    case donned

    /// Returns a Boolean value indicating whether two values are equal.
    ///
    /// Equality is the inverse of inequality. For any values `a` and `b`,
    /// `a == b` implies that `a != b` is `false`.
    ///
    /// - Parameters:
    ///   - lhs: A value to compare.
    ///   - rhs: Another value to compare.
    public static func == (a: MWDATCore.DonState, b: MWDATCore.DonState) -> Bool

    /// Hashes the essential components of this value by feeding them into the
    /// given hasher.
    ///
    /// Implement this method to conform to the `Hashable` protocol. The
    /// components used for hashing must be the same as the components compared
    /// in your type's `==` operator implementation. Call `hasher.combine(_:)`
    /// with each of these components.
    ///
    /// - Important: In your implementation of `hash(into:)`,
    ///   don't call `finalize()` on the `hasher` instance provided,
    ///   or replace it with a different instance.
    ///   Doing so may become a compile-time error in the future.
    ///
    /// - Parameter hasher: The hasher to use when combining the components
    ///   of this instance.
    public func hash(into hasher: inout Hasher)

    /// The hash value.
    ///
    /// Hash values are not guaranteed to be equal across different executions of
    /// your program. Do not save hash values to use during a future execution.
    ///
    /// - Important: `hashValue` is deprecated as a `Hashable` requirement. To
    ///   conform to `Hashable`, implement the `hash(into:)` requirement instead.
    ///   The compiler provides an implementation for `hashValue` for you.
    public var hashValue: Int { get }
}

extension DonState : Hashable {
}

extension DonState : BitwiseCopyable {
}

/// Represents whether the glasses arms are open or folded.
///
/// Reported by the connected device and surfaced on ``Device``. Folding the glasses
/// typically powers them down, so this often coincides with a disconnect.
@frozen public enum HingeState : Sendable, Equatable {

    /// The hinge state is unknown or has not been reported.
    case unknown

    /// The glasses arms are folded (closed).
    case closed

    /// The glasses arms are open.
    case open

    /// Returns a Boolean value indicating whether two values are equal.
    ///
    /// Equality is the inverse of inequality. For any values `a` and `b`,
    /// `a == b` implies that `a != b` is `false`.
    ///
    /// - Parameters:
    ///   - lhs: A value to compare.
    ///   - rhs: Another value to compare.
    public static func == (a: MWDATCore.HingeState, b: MWDATCore.HingeState) -> Bool

    /// Hashes the essential components of this value by feeding them into the
    /// given hasher.
    ///
    /// Implement this method to conform to the `Hashable` protocol. The
    /// components used for hashing must be the same as the components compared
    /// in your type's `==` operator implementation. Call `hasher.combine(_:)`
    /// with each of these components.
    ///
    /// - Important: In your implementation of `hash(into:)`,
    ///   don't call `finalize()` on the `hasher` instance provided,
    ///   or replace it with a different instance.
    ///   Doing so may become a compile-time error in the future.
    ///
    /// - Parameter hasher: The hasher to use when combining the components
    ///   of this instance.
    public func hash(into hasher: inout Hasher)

    /// The hash value.
    ///
    /// Hash values are not guaranteed to be equal across different executions of
    /// your program. Do not save hash values to use during a future execution.
    ///
    /// - Important: `hashValue` is deprecated as a `Hashable` requirement. To
    ///   conform to `Hashable`, implement the `hash(into:)` requirement instead.
    ///   The compiler provides an implementation for `hashValue` for you.
    public var hashValue: Int { get }
}

extension HingeState : Hashable {
}

extension HingeState : BitwiseCopyable {
}

/// Represents the action to launch the partner app triggered by a "Hey Meta" voice command.
///
/// This action is emitted when the user says "Hey Meta, open [app name]" and the voice assistant
/// determines that this app should be launched. Apps should handle this action by bringing their
/// main UI to the foreground, then call ``ResponseHandle/sendSuccess(actionOutput:)`` on
/// ``responseHandle`` to acknowledge the launch back to the glasses.
///
/// Example usage:
/// ```swift
/// stream.invocationsPublisher.listen { invocation in
///     guard let launchApp = invocation as? LaunchApp else { return }
///     navigateToMainScreen()
///     Task {
///         _ = await launchApp.responseHandle.sendSuccess(actionOutput: nil)
///     }
/// }
/// ```
public struct LaunchApp : MWDATCore.VoiceInvocation {

    public let responseHandle: any MWDATCore.ResponseHandle

    public let deviceIdentifier: MWDATCore.DeviceIdentifier

    public init(responseHandle: any MWDATCore.ResponseHandle, deviceIdentifier: MWDATCore.DeviceIdentifier)
}

/// Represents the connection state between a device and the Wearables Device Access Toolkit.
@frozen public enum LinkState : Equatable, Sendable {

    /// The device is not connected to the Wearables Device Access Toolkit.
    case disconnected

    /// The device is currently attempting to establish a connection with the Wearables Device Access Toolkit.
    case connecting

    /// The device is successfully connected and ready for communication.
    case connected

    /// Returns a Boolean value indicating whether two values are equal.
    ///
    /// Equality is the inverse of inequality. For any values `a` and `b`,
    /// `a == b` implies that `a != b` is `false`.
    ///
    /// - Parameters:
    ///   - lhs: A value to compare.
    ///   - rhs: Another value to compare.
    public static func == (a: MWDATCore.LinkState, b: MWDATCore.LinkState) -> Bool

    /// Hashes the essential components of this value by feeding them into the
    /// given hasher.
    ///
    /// Implement this method to conform to the `Hashable` protocol. The
    /// components used for hashing must be the same as the components compared
    /// in your type's `==` operator implementation. Call `hasher.combine(_:)`
    /// with each of these components.
    ///
    /// - Important: In your implementation of `hash(into:)`,
    ///   don't call `finalize()` on the `hasher` instance provided,
    ///   or replace it with a different instance.
    ///   Doing so may become a compile-time error in the future.
    ///
    /// - Parameter hasher: The hasher to use when combining the components
    ///   of this instance.
    public func hash(into hasher: inout Hasher)

    /// The hash value.
    ///
    /// Hash values are not guaranteed to be equal across different executions of
    /// your program. Do not save hash values to use during a future execution.
    ///
    /// - Important: `hashValue` is deprecated as a `Hashable` requirement. To
    ///   conform to `Hashable`, implement the `hash(into:)` requirement instead.
    ///   The compiler provides an implementation for `hashValue` for you.
    public var hashValue: Int { get }
}

extension LinkState : Hashable {
}

extension LinkState : BitwiseCopyable {
}

/// Groups listener tokens that share a lifecycle.
///
/// Releasing the bag (or calling ``clear()``) drops all owned tokens. Tokens
/// that cancel on deallocation tear down their subscriptions as a result, but
/// cancellation is not awaited and is not guaranteed for tokens still retained
/// elsewhere. Use ``cancelAll()`` when deterministic async cancellation is
/// required before returning from an async cleanup path.
public actor ListenerTokenBag {

    public init()

    /// Adds a token to the bag. `nil` tokens are ignored.
    nonisolated public func insert(_ token: (any MWDATCore.AnyListenerToken)?)

    /// Drops ownership of all stored tokens, in the order they were added.
    ///
    /// Each token's subscription is cancelled when the released token is
    /// deallocated — immediately if the bag held its last reference. Because this
    /// cancellation is driven by deallocation, it runs asynchronously and its
    /// completion order is not guaranteed; a token that something else still
    /// retains will not be cancelled here at all. Use ``cancelAll()`` when every
    /// subscription must be torn down deterministically before returning.
    nonisolated public func clear()

    /// Cancels every stored token, in the order it was added, then empties the bag.
    ///
    /// Each token's cancellation is awaited before the next begins, so once this
    /// method returns, every subscription has been torn down. Calling it on an
    /// already-empty bag is a no-op.
    public func cancelAll() async

    @objc deinit

    /// Retrieve the executor for this actor as an optimized, unowned
    /// reference.
    ///
    /// This property must always evaluate to the same executor for a
    /// given actor instance, and holding on to the actor must keep the
    /// executor alive.
    ///
    /// This property will be implicitly accessed when work needs to be
    /// scheduled onto this actor.  These accesses may be merged,
    /// eliminated, and rearranged with other work, and they may even
    /// be introduced when not strictly required.  Visible side effects
    /// are therefore strongly discouraged within this property.
    ///
    /// - SeeAlso: ``SerialExecutor``
    /// - SeeAlso: ``TaskExecutor``
    nonisolated final public var unownedExecutor: UnownedSerialExecutor { get }
}

/// Errors that can occur when navigating to a screen in the Meta AI app.
@objc(MWDATNavigationError) public enum NavigationError : Int, MWDATCore.DatError {

    /// The Meta AI app is not installed on the device.
    case metaAINotInstalled

    /// The app is not registered with AI glasses.
    case notRegistered

    /// A human-readable description of the error suitable for logging, debugging,
    /// and display to developers. This should return the English version of the error.
    public var description: String { get }

    /// A localized message describing what error occurred.
    public var errorDescription: String? { get }

    /// Creates a new instance with the specified raw value.
    ///
    /// If there is no value of the type that corresponds with the specified raw
    /// value, this initializer returns `nil`. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     print(PaperSize(rawValue: "Legal"))
    ///     // Prints "Optional(PaperSize.Legal)"
    ///
    ///     print(PaperSize(rawValue: "Tabloid"))
    ///     // Prints "nil"
    ///
    /// - Parameter rawValue: The raw value to use for the new instance.
    public init?(rawValue: Int)

    /// The raw type that can be used to represent all values of the conforming
    /// type.
    ///
    /// Every distinct value of the conforming type has a corresponding unique
    /// value of the `RawValue` type, but there may be values of the `RawValue`
    /// type that don't have a corresponding value of the conforming type.
    public typealias RawValue = Int

    /// The NSError domain to which this type is bridged.
    public static var _nsErrorDomain: String { get }

    /// The corresponding value of the raw type.
    ///
    /// A new instance initialized with `rawValue` will be equivalent to this
    /// instance. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     let selectedSize = PaperSize.Letter
    ///     print(selectedSize.rawValue)
    ///     // Prints "Letter"
    ///
    ///     print(selectedSize == PaperSize(rawValue: selectedSize.rawValue)!)
    ///     // Prints "true"
    public var rawValue: Int { get }
}

extension NavigationError : Equatable {
}

extension NavigationError : Hashable {
}

extension NavigationError : RawRepresentable {
}

@objc public class ObjC_AnyListenerToken : NSObject {

    @objc public func cancel()

    @objc deinit
}

/// A device selector that automatically selects the best available device.
@objc(MWDATAutoDeviceSelector) final public class ObjC_AutoDeviceSelector : MWDATCore.ObjC_DeviceSelector, @unchecked Sendable {

    /// Creates a selector that monitors ``Wearables/shared`` for devices.
    @objc public convenience init()

    @objc deinit
}

/// ObjC-compatible mirror of ``Compatibility``.
@objc(MWDATCompatibility) @frozen public enum ObjC_Compatibility : Int {

    case undefined

    case compatible

    case deviceUpdateRequired

    case sdkUpdateRequired

    /// Creates a new instance with the specified raw value.
    ///
    /// If there is no value of the type that corresponds with the specified raw
    /// value, this initializer returns `nil`. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     print(PaperSize(rawValue: "Legal"))
    ///     // Prints "Optional(PaperSize.Legal)"
    ///
    ///     print(PaperSize(rawValue: "Tabloid"))
    ///     // Prints "nil"
    ///
    /// - Parameter rawValue: The raw value to use for the new instance.
    public init?(rawValue: Int)

    /// The raw type that can be used to represent all values of the conforming
    /// type.
    ///
    /// Every distinct value of the conforming type has a corresponding unique
    /// value of the `RawValue` type, but there may be values of the `RawValue`
    /// type that don't have a corresponding value of the conforming type.
    public typealias RawValue = Int

    /// The corresponding value of the raw type.
    ///
    /// A new instance initialized with `rawValue` will be equivalent to this
    /// instance. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     let selectedSize = PaperSize.Letter
    ///     print(selectedSize.rawValue)
    ///     // Prints "Letter"
    ///
    ///     print(selectedSize == PaperSize(rawValue: selectedSize.rawValue)!)
    ///     // Prints "true"
    public var rawValue: Int { get }
}

extension ObjC_Compatibility : Equatable {
}

extension ObjC_Compatibility : Hashable {
}

extension ObjC_Compatibility : RawRepresentable {
}

extension ObjC_Compatibility : Sendable {
}

extension ObjC_Compatibility : BitwiseCopyable {
}

@objc(MWDATDevice) public class ObjC_Device : NSObject {

    @objc public var identifier: MWDATCore.DeviceIdentifier { get }

    @objc public var name: String { get }

    @objc public func nameOrId() -> String

    public var linkState: MWDATCore.LinkState { get }

    /// ObjC-accessible mirror of ``linkState``. Visible from ObjC as `linkState`.
    @objc(linkState) public var objcLinkState: MWDATCore.ObjC_LinkState { get }

    public func addLinkStateListener(_ listener: @escaping @Sendable (MWDATCore.LinkState) -> Void) -> MWDATCore.ObjC_AnyListenerToken

    /// ObjC-accessible variant of ``addLinkStateListener(_:)``. Visible from ObjC as `addLinkStateListener:`.
    @objc(addLinkStateListener:) public func objcAddLinkStateListener(_ listener: @escaping @Sendable (MWDATCore.ObjC_LinkState) -> Void) -> MWDATCore.ObjC_AnyListenerToken

    public func compatibility() -> MWDATCore.Compatibility

    /// ObjC-accessible mirror of ``compatibility()``. Visible from ObjC as `compatibility`.
    @objc(compatibility) public var objcCompatibility: MWDATCore.ObjC_Compatibility { get }

    public func addCompatibilityListener(_ listener: @escaping @Sendable (MWDATCore.Compatibility) -> Void) -> MWDATCore.ObjC_AnyListenerToken

    /// ObjC-accessible variant of ``addCompatibilityListener(_:)``. Visible from ObjC as `addCompatibilityListener:`.
    @objc(addCompatibilityListener:) public func objcAddCompatibilityListener(_ listener: @escaping @Sendable (MWDATCore.ObjC_Compatibility) -> Void) -> MWDATCore.ObjC_AnyListenerToken

    public func deviceType() -> MWDATCore.DeviceType

    @objc deinit
}

/// An Objective-C-compatible wrapper for device selectors.
@objc(MWDATDeviceSelector) public class ObjC_DeviceSelector : NSObject, @unchecked Sendable {

    /// The currently active device identifier, if any.
    @objc public var activeDevice: MWDATCore.DeviceIdentifier? { get }

    /// Adds a listener for active device changes.
    ///
    /// The listener is called with the current active device when registered and
    /// again whenever selection changes.
    ///
    /// - Parameter listener: A block called with the active device identifier, or
    ///   `nil` when no eligible device is selected.
    /// - Returns: A token that must be retained to keep the listener active.
    @objc public func addActiveDeviceListener(_ listener: @escaping @Sendable (MWDATCore.DeviceIdentifier?) -> Void) -> MWDATCore.ObjC_AnyListenerToken

    @objc deinit
}

@objc(MWDATDeviceSession) final public class ObjC_DeviceSession : NSObject, Sendable {

    @objc final public var deviceIdentifier: MWDATCore.DeviceIdentifier { get }

    /// The current state of this session.
    @objc final public var state: MWDATCore.ObjC_DeviceSessionState { get }

    @objc(start:) final public func start(_ error: NSErrorPointer = nil)

    @objc(startAndWaitUntilReadyWithCompletionHandler:) final public func startAndWaitUntilReady(completionHandler: @escaping @Sendable (NSError?) -> Void)

    /// Pauses the active session.
    @objc final public func pause()

    /// Resumes a paused session.
    @objc final public func resume()

    @objc final public func stop()

    /// Adds a listener for session state changes.
    ///
    /// - Parameter listener: A block called with the new state value.
    /// - Returns: A token that must be retained to keep the listener active.
    @objc final public func addStateListener(_ listener: @escaping @Sendable (MWDATCore.ObjC_DeviceSessionState) -> Void) -> MWDATCore.ObjC_AnyListenerToken

    @objc deinit
}

/// Represents the current state of a device session.
@objc(MWDATDeviceSessionState) @frozen public enum ObjC_DeviceSessionState : Int, Sendable {

    /// The session has been created but not yet started.
    case idle

    /// The session is connecting to the device.
    case starting

    /// The session is connected and active.
    case started

    /// The session is temporarily paused.
    case paused

    /// The session is stopping and cleaning up resources.
    case stopping

    /// The session has ended. Create a new session to reconnect.
    case stopped

    /// Creates a new instance with the specified raw value.
    ///
    /// If there is no value of the type that corresponds with the specified raw
    /// value, this initializer returns `nil`. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     print(PaperSize(rawValue: "Legal"))
    ///     // Prints "Optional(PaperSize.Legal)"
    ///
    ///     print(PaperSize(rawValue: "Tabloid"))
    ///     // Prints "nil"
    ///
    /// - Parameter rawValue: The raw value to use for the new instance.
    public init?(rawValue: Int)

    /// The raw type that can be used to represent all values of the conforming
    /// type.
    ///
    /// Every distinct value of the conforming type has a corresponding unique
    /// value of the `RawValue` type, but there may be values of the `RawValue`
    /// type that don't have a corresponding value of the conforming type.
    public typealias RawValue = Int

    /// The corresponding value of the raw type.
    ///
    /// A new instance initialized with `rawValue` will be equivalent to this
    /// instance. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     let selectedSize = PaperSize.Letter
    ///     print(selectedSize.rawValue)
    ///     // Prints "Letter"
    ///
    ///     print(selectedSize == PaperSize(rawValue: selectedSize.rawValue)!)
    ///     // Prints "true"
    public var rawValue: Int { get }
}

extension ObjC_DeviceSessionState : Equatable {
}

extension ObjC_DeviceSessionState : Hashable {
}

extension ObjC_DeviceSessionState : RawRepresentable {
}

extension ObjC_DeviceSessionState : BitwiseCopyable {
}

/// ObjC-compatible mirror of ``LinkState``.
@objc(MWDATLinkState) @frozen public enum ObjC_LinkState : Int {

    case disconnected

    case connecting

    case connected

    /// Creates a new instance with the specified raw value.
    ///
    /// If there is no value of the type that corresponds with the specified raw
    /// value, this initializer returns `nil`. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     print(PaperSize(rawValue: "Legal"))
    ///     // Prints "Optional(PaperSize.Legal)"
    ///
    ///     print(PaperSize(rawValue: "Tabloid"))
    ///     // Prints "nil"
    ///
    /// - Parameter rawValue: The raw value to use for the new instance.
    public init?(rawValue: Int)

    /// The raw type that can be used to represent all values of the conforming
    /// type.
    ///
    /// Every distinct value of the conforming type has a corresponding unique
    /// value of the `RawValue` type, but there may be values of the `RawValue`
    /// type that don't have a corresponding value of the conforming type.
    public typealias RawValue = Int

    /// The corresponding value of the raw type.
    ///
    /// A new instance initialized with `rawValue` will be equivalent to this
    /// instance. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     let selectedSize = PaperSize.Letter
    ///     print(selectedSize.rawValue)
    ///     // Prints "Letter"
    ///
    ///     print(selectedSize == PaperSize(rawValue: selectedSize.rawValue)!)
    ///     // Prints "true"
    public var rawValue: Int { get }
}

extension ObjC_LinkState : Equatable {
}

extension ObjC_LinkState : Hashable {
}

extension ObjC_LinkState : RawRepresentable {
}

extension ObjC_LinkState : Sendable {
}

extension ObjC_LinkState : BitwiseCopyable {
}

@objc(MWDATPermission) @frozen public enum ObjC_Permission : Int {

    case camera

    case microphone

    /// Provides a human-readable description of the permission.
    public var description: String { get }

    /// Creates a new instance with the specified raw value.
    ///
    /// If there is no value of the type that corresponds with the specified raw
    /// value, this initializer returns `nil`. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     print(PaperSize(rawValue: "Legal"))
    ///     // Prints "Optional(PaperSize.Legal)"
    ///
    ///     print(PaperSize(rawValue: "Tabloid"))
    ///     // Prints "nil"
    ///
    /// - Parameter rawValue: The raw value to use for the new instance.
    public init?(rawValue: Int)

    /// The raw type that can be used to represent all values of the conforming
    /// type.
    ///
    /// Every distinct value of the conforming type has a corresponding unique
    /// value of the `RawValue` type, but there may be values of the `RawValue`
    /// type that don't have a corresponding value of the conforming type.
    public typealias RawValue = Int

    /// The corresponding value of the raw type.
    ///
    /// A new instance initialized with `rawValue` will be equivalent to this
    /// instance. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     let selectedSize = PaperSize.Letter
    ///     print(selectedSize.rawValue)
    ///     // Prints "Letter"
    ///
    ///     print(selectedSize == PaperSize(rawValue: selectedSize.rawValue)!)
    ///     // Prints "true"
    public var rawValue: Int { get }
}

extension ObjC_Permission : Equatable {
}

extension ObjC_Permission : Hashable {
}

extension ObjC_Permission : RawRepresentable {
}

extension ObjC_Permission : Sendable {
}

extension ObjC_Permission : BitwiseCopyable {
}

@objc(MWDATPermissionStatus) @frozen public enum ObjC_PermissionStatus : Int {

    case granted

    case denied

    /// Creates a new instance with the specified raw value.
    ///
    /// If there is no value of the type that corresponds with the specified raw
    /// value, this initializer returns `nil`. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     print(PaperSize(rawValue: "Legal"))
    ///     // Prints "Optional(PaperSize.Legal)"
    ///
    ///     print(PaperSize(rawValue: "Tabloid"))
    ///     // Prints "nil"
    ///
    /// - Parameter rawValue: The raw value to use for the new instance.
    public init?(rawValue: Int)

    /// The raw type that can be used to represent all values of the conforming
    /// type.
    ///
    /// Every distinct value of the conforming type has a corresponding unique
    /// value of the `RawValue` type, but there may be values of the `RawValue`
    /// type that don't have a corresponding value of the conforming type.
    public typealias RawValue = Int

    /// The corresponding value of the raw type.
    ///
    /// A new instance initialized with `rawValue` will be equivalent to this
    /// instance. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     let selectedSize = PaperSize.Letter
    ///     print(selectedSize.rawValue)
    ///     // Prints "Letter"
    ///
    ///     print(selectedSize == PaperSize(rawValue: selectedSize.rawValue)!)
    ///     // Prints "true"
    public var rawValue: Int { get }
}

extension ObjC_PermissionStatus : Equatable {
}

extension ObjC_PermissionStatus : Hashable {
}

extension ObjC_PermissionStatus : RawRepresentable {
}

extension ObjC_PermissionStatus : Sendable {
}

extension ObjC_PermissionStatus : BitwiseCopyable {
}

/// A device selector that always selects a specific device.
@objc(MWDATSpecificDeviceSelector) final public class ObjC_SpecificDeviceSelector : MWDATCore.ObjC_DeviceSelector, @unchecked Sendable {

    /// Creates a selector that targets a specific device.
    ///
    /// - Parameter deviceIdentifier: The identifier of the device to select.
    @objc public init(deviceIdentifier: MWDATCore.DeviceIdentifier)

    @objc deinit
}

@objc(MWDATWearables) final public class ObjC_Wearables : NSObject, Sendable {

    @objc(configure:) public static func configure(_ error: NSErrorPointer = nil)

    /// Reset the shared state, allowing `configure()` to be called again.
    @objc public static func reset()

    @objc public static var sharedInstance: MWDATCore.ObjC_Wearables { get }

    @objc deinit

    @objc final public var registrationState: MWDATCore.RegistrationState { get }

    @objc final public func startRegistration() async throws

    @objc final public func handleUrl(_ url: URL) async throws -> Bool

    @objc final public func startUnregistration() async throws

    @objc final public func openFirmwareUpdate() async throws

    @objc final public func openDATGlassesAppUpdate() async throws

    @objc final public var devices: [MWDATCore.DeviceIdentifier] { get }

    @objc final public func deviceForIdentifier(_ identifier: MWDATCore.DeviceIdentifier) -> MWDATCore.ObjC_Device?

    @objc final public func checkPermissionStatus(_ permission: MWDATCore.ObjC_Permission) async throws -> MWDATCore.ObjC_PermissionStatus

    @objc final public func requestPermission(_ permission: MWDATCore.ObjC_Permission) async throws -> MWDATCore.ObjC_PermissionStatus

    @objc(createSessionForDeviceIdentifier:error:) final public func createSession(forDeviceIdentifier deviceIdentifier: MWDATCore.DeviceIdentifier, error: NSErrorPointer = nil) -> MWDATCore.ObjC_DeviceSession?

    /// Creates a device session using an Objective-C-compatible selector.
    ///
    /// - Parameters:
    ///   - deviceSelector: The selector that determines which device to connect to.
    ///   - error: On failure, contains the device session error.
    /// - Returns: A new device session, or `nil` if no eligible device is selected.
    @objc(createSessionWithDeviceSelector:error:) final public func createSession(deviceSelector: MWDATCore.ObjC_DeviceSelector, error: NSErrorPointer = nil) -> MWDATCore.ObjC_DeviceSession?
}

/// Represents the types of permissions that can be requested from AI glasses.
public enum Permission : Sendable, CaseIterable {

    /// Permission to access camera functionality on the connected wearable device.
    case camera

    /// Permission to access microphone functionality on the connected wearable device. Required by the
    /// Speech capability.
    case microphone

    /// Returns a Boolean value indicating whether two values are equal.
    ///
    /// Equality is the inverse of inequality. For any values `a` and `b`,
    /// `a == b` implies that `a != b` is `false`.
    ///
    /// - Parameters:
    ///   - lhs: A value to compare.
    ///   - rhs: Another value to compare.
    public static func == (a: MWDATCore.Permission, b: MWDATCore.Permission) -> Bool

    /// A type that can represent a collection of all values of this type.
    public typealias AllCases = [MWDATCore.Permission]

    /// A collection of all values of this type.
    nonisolated public static var allCases: [MWDATCore.Permission] { get }

    /// Hashes the essential components of this value by feeding them into the
    /// given hasher.
    ///
    /// Implement this method to conform to the `Hashable` protocol. The
    /// components used for hashing must be the same as the components compared
    /// in your type's `==` operator implementation. Call `hasher.combine(_:)`
    /// with each of these components.
    ///
    /// - Important: In your implementation of `hash(into:)`,
    ///   don't call `finalize()` on the `hasher` instance provided,
    ///   or replace it with a different instance.
    ///   Doing so may become a compile-time error in the future.
    ///
    /// - Parameter hasher: The hasher to use when combining the components
    ///   of this instance.
    public func hash(into hasher: inout Hasher)

    /// The hash value.
    ///
    /// Hash values are not guaranteed to be equal across different executions of
    /// your program. Do not save hash values to use during a future execution.
    ///
    /// - Important: `hashValue` is deprecated as a `Hashable` requirement. To
    ///   conform to `Hashable`, implement the `hash(into:)` requirement instead.
    ///   The compiler provides an implementation for `hashValue` for you.
    public var hashValue: Int { get }
}

extension Permission : Equatable {
}

extension Permission : Hashable {
}

/// Errors that can occur during permission requests.
@objc(MWDATPermissionError) public enum PermissionError : Int, MWDATCore.DatError {

    /// No wearable devices have been discovered or registered.
    case noDevice

    /// All discovered devices are powered off or disconnected.
    case noDeviceWithConnection

    /// A connection error occurred while communicating with the device.
    case connectionError

    /// The Meta AI app is not installed on the paired phone.
    case metaAINotInstalled

    /// A permission request is already in progress.
    case requestInProgress

    /// The permission request exceeded the allowed time limit.
    case requestTimeout

    /// An unexpected internal error occurred.
    case internalError

    /// A human-readable description of the error suitable for logging, debugging,
    /// and display to developers. This should return the English version of the error.
    public var description: String { get }

    /// A localized message describing what error occurred.
    public var errorDescription: String? { get }

    /// Creates a new instance with the specified raw value.
    ///
    /// If there is no value of the type that corresponds with the specified raw
    /// value, this initializer returns `nil`. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     print(PaperSize(rawValue: "Legal"))
    ///     // Prints "Optional(PaperSize.Legal)"
    ///
    ///     print(PaperSize(rawValue: "Tabloid"))
    ///     // Prints "nil"
    ///
    /// - Parameter rawValue: The raw value to use for the new instance.
    public init?(rawValue: Int)

    /// The raw type that can be used to represent all values of the conforming
    /// type.
    ///
    /// Every distinct value of the conforming type has a corresponding unique
    /// value of the `RawValue` type, but there may be values of the `RawValue`
    /// type that don't have a corresponding value of the conforming type.
    public typealias RawValue = Int

    /// The NSError domain to which this type is bridged.
    public static var _nsErrorDomain: String { get }

    /// The corresponding value of the raw type.
    ///
    /// A new instance initialized with `rawValue` will be equivalent to this
    /// instance. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     let selectedSize = PaperSize.Letter
    ///     print(selectedSize.rawValue)
    ///     // Prints "Letter"
    ///
    ///     print(selectedSize == PaperSize(rawValue: selectedSize.rawValue)!)
    ///     // Prints "true"
    public var rawValue: Int { get }
}

extension PermissionError : Equatable {
}

extension PermissionError : Hashable {
}

extension PermissionError : RawRepresentable {
}

/// Represents the status of a permission request.
public enum PermissionStatus : Sendable {

    /// The permission has been granted by the user.
    case granted

    /// The permission has been denied by the user.
    case denied

    /// Returns a Boolean value indicating whether two values are equal.
    ///
    /// Equality is the inverse of inequality. For any values `a` and `b`,
    /// `a == b` implies that `a != b` is `false`.
    ///
    /// - Parameters:
    ///   - lhs: A value to compare.
    ///   - rhs: Another value to compare.
    public static func == (a: MWDATCore.PermissionStatus, b: MWDATCore.PermissionStatus) -> Bool

    /// Hashes the essential components of this value by feeding them into the
    /// given hasher.
    ///
    /// Implement this method to conform to the `Hashable` protocol. The
    /// components used for hashing must be the same as the components compared
    /// in your type's `==` operator implementation. Call `hasher.combine(_:)`
    /// with each of these components.
    ///
    /// - Important: In your implementation of `hash(into:)`,
    ///   don't call `finalize()` on the `hasher` instance provided,
    ///   or replace it with a different instance.
    ///   Doing so may become a compile-time error in the future.
    ///
    /// - Parameter hasher: The hasher to use when combining the components
    ///   of this instance.
    public func hash(into hasher: inout Hasher)

    /// The hash value.
    ///
    /// Hash values are not guaranteed to be equal across different executions of
    /// your program. Do not save hash values to use during a future execution.
    ///
    /// - Important: `hashValue` is deprecated as a `Hashable` requirement. To
    ///   conform to `Hashable`, implement the `hash(into:)` requirement instead.
    ///   The compiler provides an implementation for `hashValue` for you.
    public var hashValue: Int { get }
}

extension PermissionStatus : Equatable {
}

extension PermissionStatus : Hashable {
}

/// Error conditions that can occur during the registration process.
@objc(MWDATRegistrationError) public enum RegistrationError : Int, MWDATCore.DatError {

    /// User is already registered when attempting to register again.
    case alreadyRegistered

    /// The Wearables Device Access Toolkit configuration is invalid or incomplete.
    case configurationInvalid

    /// The Meta AI app is not installed on the device, which is required for registration.
    case metaAINotInstalled

    /// Network connection is unavailable. Please check your internet connection and try again.
    case networkUnavailable

    /// An unknown error occurred during the registration process.
    case unknown

    /// The app is not authorized to register with Meta Wearables.
    case unauthorized

    /// A human-readable description of the error suitable for logging, debugging,
    /// and display to developers. This should return the English version of the error.
    public var description: String { get }

    /// A localized message describing what error occurred.
    public var errorDescription: String? { get }

    /// Creates a new instance with the specified raw value.
    ///
    /// If there is no value of the type that corresponds with the specified raw
    /// value, this initializer returns `nil`. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     print(PaperSize(rawValue: "Legal"))
    ///     // Prints "Optional(PaperSize.Legal)"
    ///
    ///     print(PaperSize(rawValue: "Tabloid"))
    ///     // Prints "nil"
    ///
    /// - Parameter rawValue: The raw value to use for the new instance.
    public init?(rawValue: Int)

    /// The raw type that can be used to represent all values of the conforming
    /// type.
    ///
    /// Every distinct value of the conforming type has a corresponding unique
    /// value of the `RawValue` type, but there may be values of the `RawValue`
    /// type that don't have a corresponding value of the conforming type.
    public typealias RawValue = Int

    /// The NSError domain to which this type is bridged.
    public static var _nsErrorDomain: String { get }

    /// The corresponding value of the raw type.
    ///
    /// A new instance initialized with `rawValue` will be equivalent to this
    /// instance. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     let selectedSize = PaperSize.Letter
    ///     print(selectedSize.rawValue)
    ///     // Prints "Letter"
    ///
    ///     print(selectedSize == PaperSize(rawValue: selectedSize.rawValue)!)
    ///     // Prints "true"
    public var rawValue: Int { get }
}

extension RegistrationError : Equatable {
}

extension RegistrationError : Hashable {
}

extension RegistrationError : RawRepresentable {
}

/// A pending registration request initiated by the Meta AI app.
///
/// Receiving this object does not start registration. The host application may present its own
/// confirmation or education UI before calling ``continueRegistration()``. Applications that do
/// not need an intermediate UI can call ``continueRegistration()`` immediately.
///
/// The SDK delivers this request through
/// ``WearablesInterface/handleUrl(_:onRegistrationRequest:)`` when your iOS app receives
/// `mwaDatAction=beginRegistration`. Continuing or cancelling returns the user to the Meta AI
/// app by default. Use ``cancelRegistration(returnToMetaAI:)`` with `false` to cancel locally.
/// Registration started by ``WearablesInterface/startRegistration()`` finishes through a
/// callback and leaves the user in your iOS app.
///
/// A request is single-use. After either decision method is called, subsequent calls throw
/// ``RegistrationRequestError/alreadyHandled``.
final public class RegistrationRequest : Sendable {

    /// The identifier created by Meta AI for this registration attempt.
    final public let flowID: String

    /// The version of the Meta AI-initiated registration protocol used by this request.
    final public let protocolVersion: Int

    /// Accepts the request and returns to the Meta AI app to finish registration.
    ///
    /// Returns the user to the Meta AI app for final validation and registration completion.
    /// Returning from this method does not mean the Meta AI app has completed that validation.
    ///
    /// - Throws: ``RegistrationRequestError`` if the request has already been handled or
    ///   registration could not be prepared or returned to the Meta AI app.
    final public func continueRegistration() async throws(MWDATCore.RegistrationRequestError)

    /// Declines the request and returns to the Meta AI app.
    ///
    /// Equivalent to calling ``cancelRegistration(returnToMetaAI:)`` with `true`. Use this
    /// method when the user explicitly cancels registration. For setup failures, present a
    /// warning and let the user choose whether to return to Meta AI before cancelling.
    ///
    /// - Throws: ``RegistrationRequestError`` if the request has already been handled or
    ///   could not be cancelled.
    final public func cancelRegistration() async throws(MWDATCore.RegistrationRequestError)

    /// Declines the request with optional navigation to the Meta AI app.
    ///
    /// User-initiated cancellation should return to Meta AI. If setup prevents registration,
    /// show a warning explaining the problem and ask whether to open Meta AI, for example in a
    /// confirmation modal. Pass `true` only after that user action allows navigation; pass
    /// `false` if the user dismisses the warning or chooses to stay in your app.
    ///
    /// Make this choice before calling either decision method. A request remains single-use
    /// even if continuing or cancelling throws an error. Existing registration is preserved.
    ///
    /// - Parameter returnToMetaAI: `true` sends a cancellation response and opens Meta AI.
    ///   `false` cancels locally, keeping the user in your app without sending a response.
    ///   The parameterless ``cancelRegistration()`` defaults to returning to Meta AI.
    /// - Throws: ``RegistrationRequestError`` if the request has already been handled or
    ///   could not be cancelled.
    final public func cancelRegistration(returnToMetaAI: Bool) async throws(MWDATCore.RegistrationRequestError)

    @objc deinit
}

/// Errors that can occur while responding to a Meta AI-initiated registration request.
@frozen public enum RegistrationRequestError : MWDATCore.DatError, Equatable {

    /// The incoming URL is a DAT registration request but is malformed or unsupported.
    case invalidRequest

    /// The request has already been continued or cancelled.
    case alreadyHandled

    /// The Device Access Toolkit configuration is invalid or incomplete.
    case configurationInvalid

    /// Network connectivity is required to prepare platform attestation.
    case networkUnavailable

    /// The Meta AI app could not be opened to finish the request.
    case metaAINotInstalled

    /// Registration preparation failed.
    case registrationFailed

    /// The registration request could not be cancelled.
    case cancellationFailed

    /// A human-readable description of the error suitable for logging, debugging,
    /// and display to developers. This should return the English version of the error.
    public var description: String { get }

    /// Returns a Boolean value indicating whether two values are equal.
    ///
    /// Equality is the inverse of inequality. For any values `a` and `b`,
    /// `a == b` implies that `a != b` is `false`.
    ///
    /// - Parameters:
    ///   - lhs: A value to compare.
    ///   - rhs: Another value to compare.
    public static func == (a: MWDATCore.RegistrationRequestError, b: MWDATCore.RegistrationRequestError) -> Bool

    /// Hashes the essential components of this value by feeding them into the
    /// given hasher.
    ///
    /// Implement this method to conform to the `Hashable` protocol. The
    /// components used for hashing must be the same as the components compared
    /// in your type's `==` operator implementation. Call `hasher.combine(_:)`
    /// with each of these components.
    ///
    /// - Important: In your implementation of `hash(into:)`,
    ///   don't call `finalize()` on the `hasher` instance provided,
    ///   or replace it with a different instance.
    ///   Doing so may become a compile-time error in the future.
    ///
    /// - Parameter hasher: The hasher to use when combining the components
    ///   of this instance.
    public func hash(into hasher: inout Hasher)

    /// The hash value.
    ///
    /// Hash values are not guaranteed to be equal across different executions of
    /// your program. Do not save hash values to use during a future execution.
    ///
    /// - Important: `hashValue` is deprecated as a `Hashable` requirement. To
    ///   conform to `Hashable`, implement the `hash(into:)` requirement instead.
    ///   The compiler provides an implementation for `hashValue` for you.
    public var hashValue: Int { get }
}

extension RegistrationRequestError : Hashable {
}

extension RegistrationRequestError : BitwiseCopyable {
}

/// Represents the current state of user registration with the Meta Wearables platform.
@objc(MWDATRegistrationState) @frozen public enum RegistrationState : Int {

    /// Registration is not available, typically due to system constraints.
    case unavailable

    /// Registration is available and can be initiated.
    case available

    /// Registration process is in progress.
    case registering

    /// User is successfully registered with the platform.
    case registered

    /// Provides a human-readable description of the registration state.
    public var description: String { get }

    /// Creates a new instance with the specified raw value.
    ///
    /// If there is no value of the type that corresponds with the specified raw
    /// value, this initializer returns `nil`. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     print(PaperSize(rawValue: "Legal"))
    ///     // Prints "Optional(PaperSize.Legal)"
    ///
    ///     print(PaperSize(rawValue: "Tabloid"))
    ///     // Prints "nil"
    ///
    /// - Parameter rawValue: The raw value to use for the new instance.
    public init?(rawValue: Int)

    /// The raw type that can be used to represent all values of the conforming
    /// type.
    ///
    /// Every distinct value of the conforming type has a corresponding unique
    /// value of the `RawValue` type, but there may be values of the `RawValue`
    /// type that don't have a corresponding value of the conforming type.
    public typealias RawValue = Int

    /// The corresponding value of the raw type.
    ///
    /// A new instance initialized with `rawValue` will be equivalent to this
    /// instance. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     let selectedSize = PaperSize.Letter
    ///     print(selectedSize.rawValue)
    ///     // Prints "Letter"
    ///
    ///     print(selectedSize == PaperSize(rawValue: selectedSize.rawValue)!)
    ///     // Prints "true"
    public var rawValue: Int { get }
}

extension RegistrationState : Equatable {
}

extension RegistrationState : Hashable {
}

extension RegistrationState : RawRepresentable {
}

extension RegistrationState : Sendable {
}

extension RegistrationState : BitwiseCopyable {
}

/// Type-safe handle for sending responses to voice invocations.
///
/// This protocol provides strong coupling between a ``VoiceInvocation`` and its response, ensuring
/// that responses can only be sent for the specific invocation they're associated with. The handle
/// also tracks response delivery status and prevents duplicate responses.
public protocol ResponseHandle : Sendable {

    /// Sends a successful response for the associated action.
    ///
    /// - Parameter actionOutput: Optional output data to include with the response.
    /// - Returns: `true` if the response was sent successfully, `false` otherwise.
    func sendSuccess(actionOutput: String?) async -> Bool

    /// Sends a failure response for the associated action.
    ///
    /// - Parameter actionOutput: Optional error details or diagnostic information.
    /// - Returns: `true` if the response was sent successfully, `false` otherwise.
    func sendFailure(actionOutput: String?) async -> Bool
}

/// A device selector that always selects a specific, predetermined device.
/// Use this when you want to target operations to a particular device by its identifier.
final public class SpecificDeviceSelector : MWDATCore.DeviceSelector {

    /// The currently active device identifier.
    final public var activeDevice: MWDATCore.DeviceIdentifier? { get }

    /// Creates a stream that immediately yields the specific device and then completes.
    final public func activeDeviceStream() -> MWDATCore.AnyAsyncSequence<MWDATCore.DeviceIdentifier?>

    /// Creates a device selector that targets a specific device.
    /// - Parameter device: The identifier of the device to always select.
    public init(device: MWDATCore.DeviceIdentifier)

    @objc deinit
}

/// Represents the thermal level reported by the connected device.
///
/// The thermal level indicates the current temperature state of the glasses.
/// Higher levels indicate progressively more severe thermal conditions, which
/// may affect device performance or trigger protective shutdowns.
@frozen public enum ThermalLevel : Sendable, Equatable {

    /// The thermal level is unknown or has not been reported.
    case unknown

    /// No thermal concern.
    case none

    /// Light thermal activity detected.
    case light

    /// Moderate thermal activity — some features may be throttled.
    case moderate

    /// Severe thermal activity — significant throttling expected.
    case severe

    /// Critical thermal level — device performance is heavily restricted.
    case critical

    /// Emergency thermal level — device is preparing for shutdown.
    case emergency

    /// The device is shutting down due to thermal conditions.
    case shutdown

    /// Returns a Boolean value indicating whether two values are equal.
    ///
    /// Equality is the inverse of inequality. For any values `a` and `b`,
    /// `a == b` implies that `a != b` is `false`.
    ///
    /// - Parameters:
    ///   - lhs: A value to compare.
    ///   - rhs: Another value to compare.
    public static func == (a: MWDATCore.ThermalLevel, b: MWDATCore.ThermalLevel) -> Bool

    /// Hashes the essential components of this value by feeding them into the
    /// given hasher.
    ///
    /// Implement this method to conform to the `Hashable` protocol. The
    /// components used for hashing must be the same as the components compared
    /// in your type's `==` operator implementation. Call `hasher.combine(_:)`
    /// with each of these components.
    ///
    /// - Important: In your implementation of `hash(into:)`,
    ///   don't call `finalize()` on the `hasher` instance provided,
    ///   or replace it with a different instance.
    ///   Doing so may become a compile-time error in the future.
    ///
    /// - Parameter hasher: The hasher to use when combining the components
    ///   of this instance.
    public func hash(into hasher: inout Hasher)

    /// The hash value.
    ///
    /// Hash values are not guaranteed to be equal across different executions of
    /// your program. Do not save hash values to use during a future execution.
    ///
    /// - Important: `hashValue` is deprecated as a `Hashable` requirement. To
    ///   conform to `Hashable`, implement the `hash(into:)` requirement instead.
    ///   The compiler provides an implementation for `hashValue` for you.
    public var hashValue: Int { get }
}

extension ThermalLevel : Hashable {
}

extension ThermalLevel : BitwiseCopyable {
}

/// Error conditions that can occur during the unregistration process.
@objc(MWDATUnregistrationError) public enum UnregistrationError : Int, MWDATCore.DatError {

    /// User is already unregistered when attempting to unregister again.
    case alreadyUnregistered

    /// The Wearables Device Access Toolkit configuration is invalid or incomplete.
    case configurationInvalid

    /// The Meta AI app is not installed on the device, which is required for unregistration.
    case metaAINotInstalled

    /// An unknown error occurred during the unregistration process.
    case unknown

    /// A human-readable description of the error suitable for logging, debugging,
    /// and display to developers. This should return the English version of the error.
    public var description: String { get }

    /// A localized message describing what error occurred.
    public var errorDescription: String? { get }

    /// Creates a new instance with the specified raw value.
    ///
    /// If there is no value of the type that corresponds with the specified raw
    /// value, this initializer returns `nil`. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     print(PaperSize(rawValue: "Legal"))
    ///     // Prints "Optional(PaperSize.Legal)"
    ///
    ///     print(PaperSize(rawValue: "Tabloid"))
    ///     // Prints "nil"
    ///
    /// - Parameter rawValue: The raw value to use for the new instance.
    public init?(rawValue: Int)

    /// The raw type that can be used to represent all values of the conforming
    /// type.
    ///
    /// Every distinct value of the conforming type has a corresponding unique
    /// value of the `RawValue` type, but there may be values of the `RawValue`
    /// type that don't have a corresponding value of the conforming type.
    public typealias RawValue = Int

    /// The NSError domain to which this type is bridged.
    public static var _nsErrorDomain: String { get }

    /// The corresponding value of the raw type.
    ///
    /// A new instance initialized with `rawValue` will be equivalent to this
    /// instance. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     let selectedSize = PaperSize.Letter
    ///     print(selectedSize.rawValue)
    ///     // Prints "Letter"
    ///
    ///     print(selectedSize == PaperSize(rawValue: selectedSize.rawValue)!)
    ///     // Prints "true"
    public var rawValue: Int { get }
}

extension UnregistrationError : Equatable {
}

extension UnregistrationError : Hashable {
}

extension UnregistrationError : RawRepresentable {
}

/// Base protocol for all voice invocations that can be received from Meta Wearables devices.
///
/// Voice invocations are events triggered by voice commands to the "Hey Meta" voice assistant.
/// Implementations of this protocol represent specific action types that apps can handle.
///
/// - SeeAlso: ``LaunchApp``
/// - SeeAlso: ``VoiceInvocationsStream``
public protocol VoiceInvocation : Sendable {
}

/// Errors that can occur while receiving or responding to voice invocations from Meta Wearables
/// devices.
///
/// Surfaced through ``VoiceInvocationsStream/errorPublisher`` and thrown from
/// ``VoiceInvocationsStream/start(deviceIdentifier:)``. Inspect the specific case to decide whether
/// to retry, reconnect, or surface a message to the user.
public enum VoiceInvocationError : MWDATCore.DatError, Equatable {

    /// No connected device matched the requested identifier.
    case deviceNotFound

    /// The provided Wearables instance is not a supported type.
    case invalidWearablesInterface

    /// The voice invocation channel is not connected.
    case channelNotConnected

    /// An unspecified channel error occurred during voice invocation.
    case channelError

    /// Failed to send the voice invocation init request.
    case failToSendInitRequest

    /// Failed to send a voice invocation message.
    case failToSendMessage

    /// The voice invocation init request returned an error.
    case initRequestError

    /// An invalid action message proto was received.
    case invalidActionMessageProto

    /// An unknown voice invocation message type was received.
    case unknownMessageType

    /// A voice invocation action failed.
    case actionFailed

    /// A voice invocation operation was attempted in an invalid session state.
    case invalidSessionState

    /// A human-readable description of the error suitable for logging, debugging,
    /// and display to developers. This should return the English version of the error.
    public var description: String { get }

    /// A localized message describing what error occurred.
    public var errorDescription: String? { get }

    /// Returns a Boolean value indicating whether two values are equal.
    ///
    /// Equality is the inverse of inequality. For any values `a` and `b`,
    /// `a == b` implies that `a != b` is `false`.
    ///
    /// - Parameters:
    ///   - lhs: A value to compare.
    ///   - rhs: Another value to compare.
    public static func == (a: MWDATCore.VoiceInvocationError, b: MWDATCore.VoiceInvocationError) -> Bool

    /// Hashes the essential components of this value by feeding them into the
    /// given hasher.
    ///
    /// Implement this method to conform to the `Hashable` protocol. The
    /// components used for hashing must be the same as the components compared
    /// in your type's `==` operator implementation. Call `hasher.combine(_:)`
    /// with each of these components.
    ///
    /// - Important: In your implementation of `hash(into:)`,
    ///   don't call `finalize()` on the `hasher` instance provided,
    ///   or replace it with a different instance.
    ///   Doing so may become a compile-time error in the future.
    ///
    /// - Parameter hasher: The hasher to use when combining the components
    ///   of this instance.
    public func hash(into hasher: inout Hasher)

    /// The hash value.
    ///
    /// Hash values are not guaranteed to be equal across different executions of
    /// your program. Do not save hash values to use during a future execution.
    ///
    /// - Important: `hashValue` is deprecated as a `Hashable` requirement. To
    ///   conform to `Hashable`, implement the `hash(into:)` requirement instead.
    ///   The compiler provides an implementation for `hashValue` for you.
    public var hashValue: Int { get }
}

extension VoiceInvocationError : Hashable {
}

/// A stream that delivers voice invocations from Meta Wearables devices.
///
/// A voice invocations stream listens for AI-initiated actions triggered by the "Hey Meta" voice
/// assistant on a connected device — for example launching your app — and surfaces them through
/// ``invocationsPublisher``. Communication errors are reported separately through
/// ``errorPublisher``. Create one instance per app, call ``start(deviceIdentifier:)`` to begin
/// listening for a device, and ``stop()`` to tear the stream down and release its connection.
///
/// ## Example
/// ```swift
/// let stream = try VoiceInvocationsStream(wearables: wearables)
/// stream.invocationsPublisher.listen { invocation in
///     guard let launchApp = invocation as? LaunchApp else { return }
///     navigateToMainScreen()
///     Task { _ = await launchApp.responseHandle.sendSuccess(actionOutput: nil) }
/// }
/// try stream.start(deviceIdentifier: deviceIdentifier)
/// ```
///
/// - SeeAlso: ``VoiceInvocation``
/// - SeeAlso: ``ResponseHandle``
@MainActor final public class VoiceInvocationsStream {

    /// Publishes voice invocations as they arrive from the connected device.
    ///
    /// Register a listener to handle each ``VoiceInvocation`` (such as ``LaunchApp``). Events are
    /// delivered on the main actor.
    @MainActor final public var invocationsPublisher: any MWDATCore.Announcer<any MWDATCore.VoiceInvocation> { get }

    /// Publishes errors that occur while communicating with the connected device.
    ///
    /// Register a listener to observe ``VoiceInvocationError`` values; these are reported
    /// independently of ``invocationsPublisher``.
    @MainActor final public var errorPublisher: any MWDATCore.Announcer<MWDATCore.VoiceInvocationError> { get }

    /// Creates a voice invocations stream backed by the given Wearables instance.
    ///
    /// - Parameter wearables: The configured ``WearablesInterface`` used to resolve and connect to
    ///   devices.
    /// - Throws: ``VoiceInvocationError/invalidWearablesInterface`` if `wearables` is not a supported
    ///   Wearables instance.
    @MainActor public init(wearables: any MWDATCore.WearablesInterface) throws

    /// Begins listening for voice invocations from the specified device.
    ///
    /// Tears down any previously active stream first, so calling this again switches the stream to a
    /// new device. Invocations are delivered through ``invocationsPublisher`` and errors through
    /// ``errorPublisher``.
    ///
    /// - Parameter deviceIdentifier: Identifies the connected device to listen to.
    /// - Throws: ``VoiceInvocationError/deviceNotFound`` if no device matches `deviceIdentifier`, or
    ///   ``VoiceInvocationError/channelNotConnected`` if the device has no active connection.
    @MainActor final public func start(deviceIdentifier: MWDATCore.DeviceIdentifier) throws

    /// Stops listening and releases the underlying device connection.
    ///
    /// Safe to call when no stream is active. After stopping, call ``start(deviceIdentifier:)`` to
    /// listen again.
    @MainActor final public func stop()

    @objc deinit
}

extension VoiceInvocationsStream : Sendable {
}

/// The entry point for configuring and accessing the Wearables Device Access Toolkit.
///
/// Provides registration, device management, permissions, and session state functionality for
/// interacting with AI glasses.
public enum Wearables {

    /// Configures the Wearables Device Access Toolkit with settings from the app bundle.
    ///
    /// This method must be called once before accessing ``shared`` or using any other Wearables Device Access Toolkit functionality.
    /// Subsequent calls will throw ``WearablesError/alreadyConfigured``.
    ///
    /// - Throws: ``WearablesError/alreadyConfigured`` if `configure()` has already been called.
    /// - Throws: ``WearablesError/missingInfoDictionary`` if the app bundle's Info.plist dictionary is unavailable.
    /// - Throws: ``WearablesError/missingBundleIdentifier`` if `CFBundleIdentifier` is unavailable or empty.
    /// - Throws: ``WearablesError/missingAppName`` if an app name cannot be read from `CFBundleDisplayName` or `CFBundleName`.
    /// - Throws: ``WearablesError/missingAppVersion`` if `CFBundleShortVersionString` is unavailable or empty.
    /// - Throws: ``WearablesError/missingBuildNumber`` if `CFBundleVersion` is unavailable or empty.
    /// - Throws: ``WearablesError/internalError`` if an unexpected error occurs during configuration.
    public static func configure() throws(MWDATCore.WearablesError)

    /// The shared Device Access Toolkit instance.
    public static var shared: any MWDATCore.WearablesInterface { get }
}

/// Errors that can occur during Device Access Toolkit configuration.
@objc(MWDATWearablesError) public enum WearablesError : Int, MWDATCore.DatError {

    /// An unexpected internal error occurred during configuration.
    case internalError

    /// The Device Access Toolkit has already been configured.
    case alreadyConfigured

    /// The app bundle configuration is invalid for an unspecified reason.
    case configurationError

    /// The app bundle's Info.plist dictionary is unavailable.
    case missingInfoDictionary

    /// The app bundle does not provide a nonempty string for `CFBundleIdentifier`.
    case missingBundleIdentifier

    /// The app name could not be read from `CFBundleDisplayName` or `CFBundleName`.
    case missingAppName

    /// The app bundle does not provide a nonempty string for `CFBundleShortVersionString`.
    case missingAppVersion

    /// The app bundle does not provide a nonempty string for `CFBundleVersion`.
    case missingBuildNumber

    /// A human-readable description of the error suitable for logging, debugging,
    /// and display to developers. This should return the English version of the error.
    public var description: String { get }

    /// A localized message describing what error occurred.
    public var errorDescription: String? { get }

    /// Creates a new instance with the specified raw value.
    ///
    /// If there is no value of the type that corresponds with the specified raw
    /// value, this initializer returns `nil`. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     print(PaperSize(rawValue: "Legal"))
    ///     // Prints "Optional(PaperSize.Legal)"
    ///
    ///     print(PaperSize(rawValue: "Tabloid"))
    ///     // Prints "nil"
    ///
    /// - Parameter rawValue: The raw value to use for the new instance.
    public init?(rawValue: Int)

    /// The raw type that can be used to represent all values of the conforming
    /// type.
    ///
    /// Every distinct value of the conforming type has a corresponding unique
    /// value of the `RawValue` type, but there may be values of the `RawValue`
    /// type that don't have a corresponding value of the conforming type.
    public typealias RawValue = Int

    /// The NSError domain to which this type is bridged.
    public static var _nsErrorDomain: String { get }

    /// The corresponding value of the raw type.
    ///
    /// A new instance initialized with `rawValue` will be equivalent to this
    /// instance. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     let selectedSize = PaperSize.Letter
    ///     print(selectedSize.rawValue)
    ///     // Prints "Letter"
    ///
    ///     print(selectedSize == PaperSize(rawValue: selectedSize.rawValue)!)
    ///     // Prints "true"
    public var rawValue: Int { get }
}

extension WearablesError : Equatable {
}

extension WearablesError : Hashable {
}

extension WearablesError : RawRepresentable {
}

/// Errors that can occur during URL handling.
@objc(MWDATWearablesHandleURLError) public enum WearablesHandleURLError : Int, MWDATCore.DatError {

    /// An unexpected internal error occurred during registration URL handling.
    case registrationError

    /// An unexpected internal error occurred during unregistration URL handling.
    case unregistrationError

    /// A human-readable description of the error suitable for logging, debugging,
    /// and display to developers. This should return the English version of the error.
    public var description: String { get }

    /// A localized message describing what error occurred.
    public var errorDescription: String? { get }

    /// Creates a new instance with the specified raw value.
    ///
    /// If there is no value of the type that corresponds with the specified raw
    /// value, this initializer returns `nil`. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     print(PaperSize(rawValue: "Legal"))
    ///     // Prints "Optional(PaperSize.Legal)"
    ///
    ///     print(PaperSize(rawValue: "Tabloid"))
    ///     // Prints "nil"
    ///
    /// - Parameter rawValue: The raw value to use for the new instance.
    public init?(rawValue: Int)

    /// The raw type that can be used to represent all values of the conforming
    /// type.
    ///
    /// Every distinct value of the conforming type has a corresponding unique
    /// value of the `RawValue` type, but there may be values of the `RawValue`
    /// type that don't have a corresponding value of the conforming type.
    public typealias RawValue = Int

    /// The NSError domain to which this type is bridged.
    public static var _nsErrorDomain: String { get }

    /// The corresponding value of the raw type.
    ///
    /// A new instance initialized with `rawValue` will be equivalent to this
    /// instance. For example:
    ///
    ///     enum PaperSize: String {
    ///         case A4, A5, Letter, Legal
    ///     }
    ///
    ///     let selectedSize = PaperSize.Letter
    ///     print(selectedSize.rawValue)
    ///     // Prints "Letter"
    ///
    ///     print(selectedSize == PaperSize(rawValue: selectedSize.rawValue)!)
    ///     // Prints "true"
    public var rawValue: Int { get }
}

extension WearablesHandleURLError : Equatable {
}

extension WearablesHandleURLError : Hashable {
}

extension WearablesHandleURLError : RawRepresentable {
}

/// The primary interface for Wearables Device Access Toolkit.
public protocol WearablesInterface : Sendable {

    /// The current registration state of the user's devices. See ``RegistrationState`` for options.
    var registrationState: MWDATCore.RegistrationState { get }

    /// Adds a listener to receive callbacks when the registration state changes. The listener is immediately called with the current state.
    /// - Parameter listener: The callback to execute when the registration state changes.
    /// - Returns: A token that can be used to cancel the listener. When the token deinits, the listener is also canceled.
    func addRegistrationStateListener(_ listener: @escaping @Sendable (MWDATCore.RegistrationState) -> Void) -> any MWDATCore.AnyListenerToken

    /// Creates an ``AsyncStream`` for observing registration state changes.
    func registrationStateStream() -> AsyncStream<MWDATCore.RegistrationState>

    /// Initiates the registration process with AI glasses.
    ///
    /// This method opens the Meta AI app where the user completes the registration flow.
    /// After the user completes the flow in the Meta AI app, your app will receive a callback
    /// URL with `metaWearablesAction=register` that must be passed to ``handleUrl(_:)`` to
    /// complete registration. On success, the user remains in your iOS app; handling this
    /// callback does not open the Meta AI app again.
    ///
    /// This app-initiated flow differs from a request initiated in the Meta AI app, which
    /// arrives with `mwaDatAction=beginRegistration` and is handled by
    /// ``handleUrl(_:onRegistrationRequest:)``.
    ///
    /// The ``registrationState`` property will be updated throughout the registration process.
    ///
    /// - Throws: ``RegistrationError`` if there is an error starting the registration process.
    func startRegistration() async throws(MWDATCore.RegistrationError)

    /// Handles callback URLs from the Meta AI app during registration and permission flows.
    ///
    /// This method must be called when your app receives a URL from the Meta AI app. This includes
    /// registration requests initiated by Meta AI and callbacks from ``startRegistration()``,
    /// ``startUnregistration()``, and permission requests.
    ///
    /// The SDK will determine if the URL is relevant to the Wearables Device Access Toolkit.
    /// If not relevant, the method returns `false` without throwing an error.
    ///
    /// ## Platform Flow
    /// On iOS, the Meta AI app returns to your app via a URL scheme callback. You must:
    /// 1. Configure your app's URL schemes in Info.plist
    /// 2. Implement URL handling in your app delegate or scene delegate
    /// 3. Call this method with the received URL
    ///
    /// ## Registration URL States
    /// A callback with `metaWearablesAction=register` completes registration started by
    /// ``startRegistration()``. On success, ``registrationState`` becomes `.registered` and
    /// the user stays in your iOS app without returning to the Meta AI app.
    ///
    /// A URL with `mwaDatAction=beginRegistration` instead represents a pending request
    /// initiated in the Meta AI app. Use ``handleUrl(_:onRegistrationRequest:)`` for that
    /// state; this overload throws a registration error because it cannot deliver the request.
    ///
    /// - Parameter url: The incoming URL to handle.
    /// - Returns: `true` if the URL was handled by the Wearables Device Access Toolkit, `false` if it's not relevant to the Wearables Device Access Toolkit.
    /// - Throws: ``WearablesHandleURLError`` if there is an error processing a relevant URL or this
    ///   overload receives a Meta AI-initiated registration request without a request callback.
    func handleUrl(_ url: URL) async throws(MWDATCore.WearablesHandleURLError) -> Bool

    /// Handles incoming URLs and delivers registration requests initiated by the Meta AI app.
    ///
    /// Use this overload when forwarding URLs that may contain a Meta AI-initiated registration
    /// request with `mwaDatAction=beginRegistration`. The callback receives a single-use
    /// ``RegistrationRequest`` that the application can continue or cancel. The callback is
    /// invoked only for the URL passed to this call. Receiving a request does not register your app.
    ///
    /// Calling ``RegistrationRequest/continueRegistration()`` returns the user to the Meta AI
    /// app for final validation and completion.
    /// Calling ``RegistrationRequest/cancelRegistration()`` returns the user to Meta AI
    /// without registering. For a setup failure, show a warning and obtain the user's choice
    /// before opening Meta AI. Use ``RegistrationRequest/cancelRegistration(returnToMetaAI:)``
    /// with `false` to cancel locally when the user chooses to stay in your app.
    ///
    /// This overload also handles the `metaWearablesAction=register` callback from
    /// ``startRegistration()``. That callback completes registration without invoking the
    /// request callback or opening the Meta AI app again, so the user stays in your iOS app.
    ///
    /// - Parameters:
    ///   - url: The incoming URL to handle.
    ///   - callback: The callback to execute if the URL contains a Meta AI-initiated registration request.
    /// - Returns: `true` if the URL was handled by the Wearables Device Access Toolkit, `false` if it
    ///   is not relevant to the Wearables Device Access Toolkit.
    /// - Throws: ``WearablesHandleURLError`` if there is an error processing a relevant URL.
    func handleUrl(_ url: URL, onRegistrationRequest callback: @escaping @Sendable (MWDATCore.RegistrationRequest) -> Void) async throws(MWDATCore.WearablesHandleURLError) -> Bool

    /// Initiates the unregistration process with AI glasses.
    ///
    /// This method opens the Meta AI app where the user completes the unregistration flow.
    /// After the user completes the flow in the Meta AI app, your app will receive a callback
    /// URL that must be passed to ``handleUrl(_:)`` to complete the unregistration.
    ///
    /// The ``registrationState`` property will be updated throughout the unregistration process.
    ///
    /// - Throws: ``UnregistrationError`` if there is an error starting the unregistration process.
    func startUnregistration() async throws(MWDATCore.UnregistrationError)

    /// Opens the firmware update screen in the Meta AI app for the connected device.
    ///
    /// This method launches the Meta AI app and navigates directly to the firmware update screen.
    /// The user can then check for and install any available firmware updates.
    ///
    /// - Throws: ``NavigationError/notRegistered`` if the app is not registered with AI glasses.
    /// - Throws: ``NavigationError/metaAINotInstalled`` if the Meta AI app is not installed.
    func openFirmwareUpdate() async throws(MWDATCore.NavigationError)

    /// Opens the DAT glasses app update screen in the Meta AI app.
    ///
    /// Developer mode apps are routed to the developer app management surface, while
    /// production apps are routed to the app connections page for the configured Meta app identifier.
    ///
    /// - Throws: ``NavigationError/notRegistered`` if the app is not registered with AI glasses.
    /// - Throws: ``NavigationError/metaAINotInstalled`` if the Meta AI app is not installed.
    func openDATGlassesAppUpdate() async throws(MWDATCore.NavigationError)

    /// The current list of devices available.
    var devices: [MWDATCore.DeviceIdentifier] { get }

    /// Adds a listener to receive callbacks when the device list changes. The listener is immediately called with the current devices.
    /// - Parameter listener: The callback to execute when the device list changes.
    /// - Returns: A token that can be used to cancel the listener. When the token deinits, the listener is also canceled.
    func addDevicesListener(_ listener: @escaping @Sendable ([MWDATCore.DeviceIdentifier]) -> Void) -> any MWDATCore.AnyListenerToken

    /// Creates an ``AsyncStream`` for observing device list changes.
    func devicesStream() -> AsyncStream<[MWDATCore.DeviceIdentifier]>

    /// Fetch the underlying ``Device`` object for a given ``DeviceIdentifier``.
    /// - Parameter identifier: The device identifier to fetch.
    /// - Returns: The ``Device`` object for the given device identifier.
    func deviceForIdentifier(_ identifier: MWDATCore.DeviceIdentifier) -> MWDATCore.Device?

    /// Checks if a specific permission is granted for the current application.
    /// - Parameter permission: The type of permission to check.
    /// - Returns: The status of the permission, as a ``PermissionStatus``.
    /// - Throws: ``PermissionError`` if the operation fails.
    func checkPermissionStatus(_ permission: MWDATCore.Permission) async throws(MWDATCore.PermissionError) -> MWDATCore.PermissionStatus

    /// Requests a specific permission on AI glasses.
    ///
    /// This method opens the Meta AI app where the user completes the permission request flow.
    /// After the user responds in the Meta AI app, your app will receive a callback URL
    /// that must be passed to ``handleUrl(_:)`` to complete the permission request.
    ///
    /// - Parameter permission: The type of permission to request.
    /// - Returns: The ``PermissionStatus`` after the user responds.
    /// - Throws: ``PermissionError`` if there is an error starting the permission request process.
    func requestPermission(_ permission: MWDATCore.Permission) async throws(MWDATCore.PermissionError) -> MWDATCore.PermissionStatus

    /// Creates a new ``DeviceSession`` for the device resolved by the given selector.
    ///
    /// Fails if a non-stopped session already exists for the resolved device.
    /// After the session has stopped or been released, a new one can be created.
    /// Call ``DeviceSession/start()`` to connect, then add capabilities such as
    /// ``DeviceSession/addCamera(config:)`` once the session reaches ``DeviceSessionState/started``.
    ///
    /// - Parameter deviceSelector: The selector that determines which device to connect to.
    /// - Returns: A new ``DeviceSession``.
    /// - Throws: ``DeviceSessionError/notRegistered`` if the app is not registered.
    /// - Throws: ``DeviceSessionError/noEligibleDevice`` if no device is resolved by the selector.
    /// - Throws: ``DeviceSessionError/sessionAlreadyExists`` if an active session already exists for this device.
    func createSession(deviceSelector: any MWDATCore.DeviceSelector) throws(MWDATCore.DeviceSessionError) -> MWDATCore.DeviceSession
}

extension WearablesInterface {

    /// Handles incoming URLs and delivers registration requests initiated by the Meta AI app.
    ///
    /// Use this overload when forwarding URLs that may contain a Meta AI-initiated registration
    /// request with `mwaDatAction=beginRegistration`. The callback receives a single-use
    /// ``RegistrationRequest`` that the application can continue or cancel. The callback is
    /// invoked only for the URL passed to this call. Receiving a request does not register your app.
    ///
    /// Calling ``RegistrationRequest/continueRegistration()`` returns the user to the Meta AI
    /// app for final validation and completion.
    /// Calling ``RegistrationRequest/cancelRegistration()`` returns the user to Meta AI
    /// without registering. For a setup failure, show a warning and obtain the user's choice
    /// before opening Meta AI. Use ``RegistrationRequest/cancelRegistration(returnToMetaAI:)``
    /// with `false` to cancel locally when the user chooses to stay in your app.
    ///
    /// This overload also handles the `metaWearablesAction=register` callback from
    /// ``startRegistration()``. That callback completes registration without invoking the
    /// request callback or opening the Meta AI app again, so the user stays in your iOS app.
    ///
    /// - Parameters:
    ///   - url: The incoming URL to handle.
    ///   - callback: The callback to execute if the URL contains a Meta AI-initiated registration request.
    /// - Returns: `true` if the URL was handled by the Wearables Device Access Toolkit, `false` if it
    ///   is not relevant to the Wearables Device Access Toolkit.
    /// - Throws: ``WearablesHandleURLError`` if there is an error processing a relevant URL.
    public func handleUrl(_ url: URL, onRegistrationRequest _: @escaping @Sendable (MWDATCore.RegistrationRequest) -> Void) async throws(MWDATCore.WearablesHandleURLError) -> Bool
}

extension WearablesInterface {

    /// Creates an ``AsyncStream`` for observing registration state changes.
    public func registrationStateStream() -> AsyncStream<MWDATCore.RegistrationState>

    /// Creates an ``AsyncStream`` for observing device list changes.
    public func devicesStream() -> AsyncStream<[MWDATCore.DeviceIdentifier]>
}

@objc extension NSNotification {

    @objc public static let wearablesRegistrationStateChanged: Notification.Name

    @objc public static let wearablesDevicesChanged: Notification.Name
}

extension NSNotification.Name {

    /// Posted when a DeviceSession is created via `createSession(deviceSelector:)`.
    /// The `object` is the `DeviceSession` instance.
    public static let mwdatDeviceSessionCreated: Notification.Name
}

extension AsyncSequence where Self : Sendable {

    public func eraseToAnySequence() -> MWDATCore.AnyAsyncSequence<Self.Element>
}

