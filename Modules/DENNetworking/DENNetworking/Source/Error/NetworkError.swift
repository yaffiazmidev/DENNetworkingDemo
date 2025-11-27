import Foundation

public struct NetworkErrorResponse: Codable {
    public let success: Bool?
    public let message: String?
}

public enum NetworkError: Error {
    case connectivity
    case invalidData
    case invalidDataWith(description: ErrorDescription?, data: Data)
    case responseFailure(ErrorNetworkResponse)
    case invalidResponse
    case unauthorized
    case forbidden
    case notFound
    case serverError(statusCode: Int)
    case decodingError(error: Error)
    case unknownError
    case cancelled
    case url(Error)
    case generic(Error)
}

extension NetworkError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .connectivity:
            return NSLocalizedString("Network error.", comment: "Error Connectivity")
        case .invalidData:
            return NSLocalizedString("Invalid Data.", comment: "Invalid Data")
        case .invalidDataWith:
            return NSLocalizedString("Invalid Data.", comment: "Invalid Data")
        case .responseFailure(let response):
            return NSLocalizedString("Request Failure. \(response.message)", comment: "Response Failure")
        case .invalidResponse:
            return "Invalid response from server."
        case .unauthorized:
            return "Unauthorized access. Please check your credentials."
        case .forbidden:
            return "Access forbidden. You don't have permission."
        case .notFound:
            return "The requested resource could not be found."
        case .serverError(let statusCode):
            return "Server error occurred. Status code: \(statusCode)"
        case .decodingError(let error):
            return "Failed to decode response data with error: \(error.localizedDescription)."
        case .unknownError:
            return "An unknown error occurred."
        case .cancelled:
            return "canceled request"
        case .url(let error):
            return "URL error: \(error.localizedDescription)"
        case .generic(let error):
            return "Something went wrong: \(error.localizedDescription)"
        }
    }
}
