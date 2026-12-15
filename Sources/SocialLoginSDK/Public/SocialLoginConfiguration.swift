import Foundation

public struct BackendConfiguration: Sendable {
    /// Appauth gateway base URL. Prefer Info.plist keys (`SocialLoginStagingBaseURL` /
    /// `SocialLoginProductionBaseURL`) or pass explicitly to override.
    /// Examples: `https://rmax-dev.nomadsplits.com/appauth/` (Dev),
    /// `https://rmax.nomadsplits.com/appauth/` (Prod). Trailing slash recommended.
    public let baseURL: URL
    /// Business-line client identifier sent as the `X-Client-Id` request header.
    /// Prefer Info.plist `SocialLoginClientID` (or per-environment overrides) or pass explicitly.
    public let clientID: String
    public let deviceID: String?
    public let additionalHeaders: [String: String]
    /// Optional per-request timeout in seconds for appauth HTTP calls.
    /// When `nil`, the URLSession / system default timeout is used (typically 60s for
    /// `URLSession.shared`). Values below 1 are clamped to 1 when applied.
    public let requestTimeoutSeconds: Int?
    /// Optional project channel sent as `X-Channel-Id`, for example `lla-ios`, `a1-ios`, or `nomadwise-ios`.
    /// Empty values are omitted. When this `BackendConfiguration` is built from Info.plist, the SDK reads `SocialLoginChannelID`.
    public let channelID: String?

    /// Creates a backend configuration for the official appauth gateway.
    /// Host apps typically only need `baseURL` and `clientID`. API paths are fixed in the SDK.
    /// `channelID` is sent only when non-empty. `X-Request-Source` is always `ios`.
    public init(
        baseURL: URL,
        clientID: String,
        deviceID: String? = nil,
        additionalHeaders: [String: String] = [:],
        requestTimeoutSeconds: Int? = nil,
        channelID: String? = nil
    ) {
        self.baseURL = baseURL
        self.clientID = clientID
        self.deviceID = deviceID
        self.additionalHeaders = additionalHeaders
        self.requestTimeoutSeconds = requestTimeoutSeconds
        self.channelID = Self.normalizedOptionalHeader(channelID)
    }

    private static func normalizedOptionalHeader(_ value: String?) -> String? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else {
            return nil
        }
        return trimmed
    }

    func resolvedDeviceID() -> String {
        deviceID ?? DeviceIdentifierProvider.currentDeviceID()
    }

    /// Joins `path` onto `baseURL`. Leading `/` on `path` is stripped so `/appauth/` is preserved.
    /// Example: base `…/appauth/` + `/auth/social/nonce` → `…/appauth/auth/social/nonce`.
    func makeURL(path: String) -> URL? {
        let relativePath = path.hasPrefix("/") ? String(path.dropFirst()) : path
        guard !relativePath.isEmpty else { return baseURL.absoluteURL }
        return URL(string: relativePath, relativeTo: baseURL)?.absoluteURL
    }
}

public struct SocialLoginConfiguration: Sendable {
    public let environment: SocialLoginEnvironment
    /// From Info.plist `GIDClientID` after `setup` resolves credentials.
    let googleClientID: String?
    /// From Info.plist `GIDServerClientID` after `setup` resolves credentials.
    let googleServerClientID: String?
    /// From Info.plist `FacebookAppID` after `setup` resolves credentials.
    let facebookAppID: String?
    /// From Info.plist `FacebookClientToken` after `setup` resolves credentials.
    let facebookClientToken: String?
    public let facebook: FacebookSignInConfiguration
    public let apple: AppleSignInConfiguration
    /// Optional. When omitted, the SDK reads environment-specific Base URL / Client ID from Info.plist.
    /// Every successful sign-in exchanges provider credentials for backend tokens.
    public let backend: BackendConfiguration?
    /// Returns the current `Accept-Language` value for appauth requests.
    /// Called synchronously for each request and may run off the main thread.
    /// A missing or blank value falls back to `backend.additionalHeaders`, then `en`.
    public let acceptLanguageProvider: (@Sendable () -> String?)?

    /// Google / Facebook client credentials are read only from Info.plist
    /// (`GIDClientID`, `GIDServerClientID`, `FacebookAppID`, `FacebookClientToken`).
    /// `backend` may be omitted when declared in Info.plist. `environment` is required.
    public init(
        environment: SocialLoginEnvironment,
        facebook: FacebookSignInConfiguration = FacebookSignInConfiguration(),
        apple: AppleSignInConfiguration = AppleSignInConfiguration(),
        backend: BackendConfiguration? = nil,
        acceptLanguageProvider: (@Sendable () -> String?)? = nil
    ) {
        self.environment = environment
        self.googleClientID = nil
        self.googleServerClientID = nil
        self.facebookAppID = nil
        self.facebookClientToken = nil
        self.facebook = facebook
        self.apple = apple
        self.backend = backend
        self.acceptLanguageProvider = acceptLanguageProvider
    }

    init(
        environment: SocialLoginEnvironment,
        googleClientID: String?,
        googleServerClientID: String?,
        facebookAppID: String?,
        facebookClientToken: String?,
        facebook: FacebookSignInConfiguration,
        apple: AppleSignInConfiguration,
        backend: BackendConfiguration?,
        acceptLanguageProvider: (@Sendable () -> String?)?
    ) {
        self.environment = environment
        self.googleClientID = googleClientID
        self.googleServerClientID = googleServerClientID
        self.facebookAppID = facebookAppID
        self.facebookClientToken = facebookClientToken
        self.facebook = facebook
        self.apple = apple
        self.backend = backend
        self.acceptLanguageProvider = acceptLanguageProvider
    }
}
