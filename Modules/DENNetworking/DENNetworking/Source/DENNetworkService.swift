import Foundation

public protocol DENNetworkRequest {
    @discardableResult
    func request<T: Codable>(
        from request: URLRequest
    ) async throws -> Result<T, NetworkError>
    
    @discardableResult
    func request<T: Codable>(
        from request: URLRequest
    ) async throws -> T
}

public class DENNetworkService: NSObject, DENNetworkRequest {
    
    private let client: HTTPClient
    private let networkMonitor: DENNetworkMonitorProtocol
    
    public init(
        client: HTTPClient = URLSessionHTTPClient(),
        networkMonitor: DENNetworkMonitorProtocol = DENNetworkMonitor()
    ) {
        self.client = client
        self.networkMonitor = networkMonitor
    }
    
    @discardableResult
    public func request<T: Codable>(
        from request: URLRequest
    ) async throws -> Result<T, NetworkError> {
        
        guard networkMonitor.isConnected else {
            throw NetworkError.connectivity
        }
        
        let (data, response) = try await client.requestAsync(from: request)
                
        do {
            let result = try DENMapper<T>.map(data, from: response)
            return .success(result)
        } catch {
            throw NetworkError.decodingError(error: error)
        }
    }
    
    @discardableResult
    public func request<T: Codable>(
        from request: URLRequest
    ) async throws -> T {
        guard networkMonitor.isConnected else {
            throw NetworkError.connectivity
        }
        
        let (data, response) = try await client.requestAsync(from: request)
        
        do {
            let result = try DENMapper<T>.map(data, from: response)
            return result
        } catch {
            throw NetworkError.decodingError(error: error)
        }
    }
}
