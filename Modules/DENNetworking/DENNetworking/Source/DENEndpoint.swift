import Foundation

public protocol DENEndpoint {
    associatedtype ResponseType: Codable
    
    var urlRequest: URLRequest { get }
}

public struct APIEndpoint<R: Codable>: DENEndpoint {
    public typealias ResponseType = R
    
    public let urlRequest: URLRequest
    
    public init(_ urlRequest: URLRequest) {
        self.urlRequest = urlRequest
    }
}
