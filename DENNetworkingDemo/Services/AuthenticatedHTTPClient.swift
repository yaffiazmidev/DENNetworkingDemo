import Foundation
import DENNetworking

class AuthenticatedHTTPClient: HTTPClient {
    
    private let client: HTTPClient
    private let config: NetworkConfigurable
    
    typealias Result = HTTPClient.Result
    
    init(decoratee: HTTPClient, config: NetworkConfigurable) {
        self.client = decoratee
        self.config = config
    }
    
    func requestAsync(from request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let request = await enrich(request, with: config)
        return try await client.requestAsync(from: request)
    }
}

private extension AuthenticatedHTTPClient {
    func enrich(_ request: URLRequest, with config: NetworkConfigurable) -> URLRequest {
        
        guard var requestURL = request.url else { return request }
        
        requestURL = requestURL.absoluteString.first == "/" ? URL(string: "\(config.baseURL)\(requestURL.absoluteString)")! : requestURL
        
        guard var urlComponents = URLComponents(string: requestURL.absoluteString) else { return request }
        
        var queryItems: [URLQueryItem] = urlComponents.queryItems ?? []
        config.queryParameters.forEach {
            queryItems.append(URLQueryItem(name: $0.key, value: $0.value))
        }
        
        urlComponents.queryItems = queryItems
        
        guard let authenticatedRequestURL = urlComponents.url else { return request }
        
        var signedRequest = request
        signedRequest.url = authenticatedRequestURL
        signedRequest.allHTTPHeaderFields = config.headers
        return signedRequest
    }
}
