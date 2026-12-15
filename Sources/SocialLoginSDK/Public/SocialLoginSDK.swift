import Foundation
import UIKit

@_exported import FacebookCore

public enum SocialLoginSDK {
    private static let manager = SocialLoginManager()

    /// Configures backend / provider credentials for this process.
    /// Safe for the main app and app extensions (e.g. Widget); does not require `UIApplication`.
    ///
    /// When Facebook Login is enabled in the **main app**, call
    /// `ApplicationDelegate.shared.application(_:didFinishLaunchingWithOptions:)` **before**
    /// `setup` (Meta requirement). Extensions should not call the Facebook app lifecycle hook.
    /// (`ApplicationDelegate` is available via this module’s FacebookCore re-export.)
    ///
    /// Does not load or persist sessions — the host owns token storage.
    @discardableResult
    public static func setup(
        configuration: SocialLoginConfiguration
    ) -> SocialLoginError? {
        manager.configure(configuration)
    }

    public static func isProviderConfigured(_ provider: SocialLoginProvider) -> Bool {
        manager.isProviderConfigured(provider)
    }

    public static func signIn(
        provider: SocialLoginProvider,
        from viewController: UIViewController,
        completion: @escaping (Result<SocialLoginSession, SocialLoginError>) -> Void
    ) {
        manager.signIn(provider: provider, from: viewController, completion: completion)
    }

    public static func refreshToken(
        _ refreshToken: String,
        completion: @escaping (Result<SocialLoginTokenRefresh, SocialLoginError>) -> Void
    ) {
        manager.refreshToken(refreshToken, completion: completion)
    }

    /// Signs out of the backend when `accessToken` is set, then clears all provider SDK sessions.
    /// Host must clear its own persisted tokens.
    public static func signOut(accessToken: String?) {
        manager.signOut(accessToken: accessToken)
    }

    @discardableResult
    public static func handleOpenURL(_ url: URL) -> Bool {
        manager.handleOpenURL(url)
    }

    // MARK: - Email auth (networking only; host builds UI)

    /// The legacy `language` argument is ignored. Configure the `Accept-Language` header at setup.
    public static func requestEmailSignUpCode(
        email: String,
        language _: String? = nil,
        completion: @escaping (Result<EmailCodeSendResult, SocialLoginError>) -> Void
    ) {
        manager.requestEmailSignUpCode(
            email: email,
            completion: completion
        )
    }

    public static func completeEmailSignUp(
        email: String,
        code: String,
        password: String,
        completion: @escaping (Result<SocialLoginSession, SocialLoginError>) -> Void
    ) {
        manager.completeEmailSignUp(
            email: email,
            code: code,
            password: password,
            completion: completion
        )
    }

    /// Pre-checks an email OTP without consuming it (`POST /auth/code/check`).
    /// Host must still send the same `code` to the consuming API (sign-up / reset / change).
    public static func checkEmailCode(
        purpose: EmailCodeCheckPurpose,
        code: String,
        email: String? = nil,
        accessToken: String? = nil,
        completion: @escaping (Result<Void, SocialLoginError>) -> Void
    ) {
        manager.checkEmailCode(
            purpose: purpose,
            code: code,
            email: email,
            accessToken: accessToken,
            completion: completion
        )
    }

    public static func signInWithEmail(
        email: String,
        password: String,
        completion: @escaping (Result<SocialLoginSession, SocialLoginError>) -> Void
    ) {
        manager.signInWithEmail(email: email, password: password, completion: completion)
    }

    public static func isEmailRegistered(
        email: String,
        completion: @escaping (Result<EmailRegistrationStatus, SocialLoginError>) -> Void
    ) {
        manager.isEmailRegistered(email: email, completion: completion)
    }

    /// The legacy `language` argument is ignored. Configure the `Accept-Language` header at setup.
    public static func requestPasswordResetCode(
        email: String,
        language _: String? = nil,
        completion: @escaping (Result<EmailCodeSendResult, SocialLoginError>) -> Void
    ) {
        manager.requestPasswordResetCode(
            email: email,
            completion: completion
        )
    }

    public static func resetPassword(
        email: String,
        code: String,
        newPassword: String,
        completion: @escaping (Result<Void, SocialLoginError>) -> Void
    ) {
        manager.resetPassword(
            email: email,
            code: code,
            newPassword: newPassword,
            completion: completion
        )
    }

    /// The legacy `language` argument is ignored. Configure the `Accept-Language` header at setup.
    public static func requestPasswordChangeCode(
        accessToken: String,
        language _: String? = nil,
        completion: @escaping (Result<EmailCodeSendResult, SocialLoginError>) -> Void
    ) {
        manager.requestPasswordChangeCode(
            accessToken: accessToken,
            completion: completion
        )
    }

    public static func changePassword(
        accessToken: String,
        currentPassword: String,
        newPassword: String,
        completion: @escaping (Result<Void, SocialLoginError>) -> Void
    ) {
        manager.changePasswordWithCurrent(
            accessToken: accessToken,
            currentPassword: currentPassword,
            newPassword: newPassword,
            completion: completion
        )
    }

    public static func changePassword(
        accessToken: String,
        code: String,
        newPassword: String,
        completion: @escaping (Result<Void, SocialLoginError>) -> Void
    ) {
        manager.changePasswordWithCode(
            accessToken: accessToken,
            code: code,
            newPassword: newPassword,
            completion: completion
        )
    }
}
