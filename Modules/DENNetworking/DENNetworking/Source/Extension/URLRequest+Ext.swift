import Foundation

public extension URLRequest {
    
    struct Builder {
        
        public enum HTTPMethod: String {
            case GET
            case POST
            case PUT
            case PATCH
            case DELETE
            case UPDATE
        }
        
        private var components = URLComponents()
        private var method: HTTPMethod = .GET
        private var headers: [String: String] = [:]
        private var body: Data?
        
        private init() {}
        
        static func url(_ url: URL) -> Builder {
            var builder = Builder()
            builder.components.scheme = url.scheme
            builder.components.host = url.host
            builder.components.path = url.path
            return builder
        }
        
        static func path(_ path: String) -> Builder {
            var builder = Builder()
            builder.components.path += path
            return builder
        }
        
        // ===========
        public func method(_ method: HTTPMethod) -> Builder {
            var builder = self
            builder.method = method
            return builder
        }
        
        public func path(_ path: String) -> Builder {
            var builder = self
            builder.components.path += path
            return builder
        }
        
        public func headers(_ headers: [String: String]) -> Builder {
            var builder = self
            builder.headers = headers
            return builder
        }
        
        public func body(data: Encodable) -> Builder {
            var builder = self
            builder.body = try? JSONEncoder().encode(data)
            return builder
        }
        
        public func queries(_ queries: [String: String?]) -> Builder {
            var builder = self
            builder.components.queryItems = queries.compactMap { .init(name: $0.key, value: $0.value) }
            return builder
        }
        
        public func queriesEncodable(_ queries: Encodable?) -> Builder {
            var builder = self
            
            guard let queryParameters = queries?.toDictionary() else {
                builder.components.queryItems = nil
                return builder
            }
            
            var urlQueryItems = [URLQueryItem]()
            urlQueryItems = queryParameters.compactMap({ URLQueryItem(name: $0.key, value: "\($0.value)") })
            builder.components.queryItems = !urlQueryItems.isEmpty ? urlQueryItems : nil
            return builder
        }
        
        public func build() -> URLRequest {
            guard let url = components.url else {
                fatalError("URL is not set")
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = method.rawValue
            request.allHTTPHeaderFields = headers
            request.httpBody = body
            
            return request
        }
    }
    
    static func url(_ url: URL) -> Builder {
        return Builder.url(url)
    }
    
    static func path(_ path: String) -> Builder {
        return Builder.path(path)
    }
}

extension URLRequest {

    /// Generates a cURL command string from the URLRequest
    /// - Parameter prettyPrint: If true, formats with line breaks for readability
    /// - Returns: A valid cURL command string that can be executed in Terminal
    func toCURL(prettyPrint: Bool = false) -> String {
        let newLine = prettyPrint ? " \\\n  " : " "
        var components: [String] = ["curl"]

        // Method
        if let method = httpMethod, method != "GET" {
            components.append("-X \(method)")
        }

        // URL
        if let url = url?.absoluteString {
            components.append("'\(url)'")
        }

        // Headers
        if let headers = allHTTPHeaderFields {
            for (key, value) in headers.sorted(by: { $0.key < $1.key }) {
                let escapedValue = value.replacingOccurrences(of: "'", with: "'\\''")
                components.append("-H '\(key): \(escapedValue)'")
            }
        }

        // Body
        if let body = httpBody, !body.isEmpty {
            if let bodyString = String(data: body, encoding: .utf8) {
                let escapedBody = bodyString.replacingOccurrences(of: "'", with: "'\\''")
                components.append("-d '\(escapedBody)'")
            } else {
                // Binary data - convert to base64
                let base64 = body.base64EncodedString()
                components.append("--data-binary '@-' <<< $(echo '\(base64)' | base64 -d)")
            }
        }

        return components.joined(separator: newLine)
    }

    /// Generates a formatted multi-line cURL command for better readability
    func toPrettyCURL() -> String {
        toCURL(prettyPrint: true)
    }
}
