import Foundation

public struct ErrorNetworkRemoteResponse: Codable {
    public let code, message, data: String?
}

public struct ErrorDescription: Codable {
    public let code, message: String?
}

public struct ErrorNetworkResponse: Hashable {
    public let code, message: String
    public let data: Data?
    
    public init(code: String, message: String, data: Data? = nil){
        self.code = code
        self.message = message
        self.data = data
    }
    
    public static func fromRemote(_ error: ErrorNetworkRemoteResponse) -> ErrorNetworkResponse {
        return ErrorNetworkResponse(
            code: error.code ?? "Unknown",
            message: error.data ?? error.message ?? "Unknown Error"
        )
    }
}

// MARK: - Helper Methods
public extension ErrorNetworkResponse {
    func asError() -> Error {
        return NSError(domain: "NetworkError", code: Int(code) ?? 0, userInfo: [
            NSLocalizedDescriptionKey: message,
            "Data": data as Any
        ])
    }
}
