import Foundation

enum AppConfig {

    // MARK: - Debug Fallback Values
    // Used when xcconfig is not properly linked (development only)

    #if DEBUG
    private enum Fallback {
        static let apiKey = "524c1cb44f3108915ee3dd519f3e45bd"
        static let apiBaseURL = "api.themoviedb.org"
        static let apiImageBaseURL = "image.tmdb.org"
    }
    #endif

    // MARK: - API Configuration

    static var apiKey: String {
        value(for: "API_KEY", fallback: Fallback.apiKey)
    }

    static var apiBaseURL: URL {
        let host = value(for: "API_BASE_URL", fallback: Fallback.apiBaseURL)
        guard let url = URL(string: "https://\(host)/3") else {
            fatalError("Invalid API_BASE_URL in configuration")
        }
        return url
    }

    static var apiImageBaseURL: URL {
        let host = value(for: "API_IMAGE_BASE_URL", fallback: Fallback.apiImageBaseURL)
        guard let url = URL(string: "https://\(host)") else {
            fatalError("Invalid API_IMAGE_BASE_URL in configuration")
        }
        return url
    }

    // MARK: - Environment

    static var isDebug: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }

    static var environment: Environment {
        isDebug ? .debug : .release
    }

    enum Environment: String {
        case debug = "Debug"
        case release = "Release"
    }

    // MARK: - Private Helpers

    private static func value(for key: String, fallback: String) -> String {
        // Try to get value from Info.plist (populated by xcconfig)
        if let value = Bundle.main.infoDictionary?[key] as? String,
           !value.isEmpty,
           !value.hasPrefix("$(") { // Ensure it's not an unresolved variable
            return value
        }

        // Fallback for DEBUG builds when xcconfig not linked
        #if DEBUG
        print("⚠️ [AppConfig] Using fallback value for '\(key)'. Link xcconfig in Xcode for production.")
        return fallback
        #else
        fatalError("Missing configuration key: \(key). Ensure xcconfig is properly set up.")
        #endif
    }
}
