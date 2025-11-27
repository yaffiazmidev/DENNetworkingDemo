import Foundation
import DENNetworking

class DIContainer {
    static let shared = DIContainer()
    private let lock = NSLock()
    private var _httpClient: HTTPClient?

    var httpClient: HTTPClient {
        lock.lock()
        defer { lock.unlock() }

        if let client = _httpClient {
            return client
        }

        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 10.0
        configuration.timeoutIntervalForResource = 10.0
        configuration.httpMaximumConnectionsPerHost = 10

        let client = URLSessionHTTPClient(session: URLSession(configuration: configuration))
        _httpClient = client
        return client
    }
}
