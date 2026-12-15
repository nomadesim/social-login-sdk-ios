import Foundation

enum BackendRequestBuilder {
    static func makeRequest(
        url: URL,
        method: String,
        backend: BackendConfiguration,
        accessToken: String? = nil,
        acceptLanguage: String? = nil
    ) -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(backend.clientID, forHTTPHeaderField: "X-Client-Id")
        request.setValue(backend.resolvedDeviceID(), forHTTPHeaderField: "X-Device-Id")

        if let accessToken, !accessToken.isEmpty {
            request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        }

        backend.additionalHeaders.forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }

        let languageHeader = "Accept-Language"
        let language = nonBlank(acceptLanguage)
            ?? nonBlank(request.value(forHTTPHeaderField: languageHeader))
            ?? "en"
        request.setValue(language, forHTTPHeaderField: languageHeader)

        // Fixed for this iOS SDK. Applied after additionalHeaders so the host cannot replace it.
        request.setValue("ios", forHTTPHeaderField: "X-Request-Source")
        if let channelID = backend.channelID {
            request.setValue(channelID, forHTTPHeaderField: "X-Channel-Id")
        }

        // Always last: one fresh UUID per HTTP attempt (including retries).
        request.setValue(UUID().uuidString.lowercased(), forHTTPHeaderField: "X-Request-Id")

        return request
    }

    private static func nonBlank(_ value: String?) -> String? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else {
            return nil
        }
        return value
    }
}
