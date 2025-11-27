import Foundation

public final class DENMapper<Response: Codable> {
    
    public static func map(_ data: Data, from response: HTTPURLResponse) throws -> Response {
        guard response.statusCode.isOK() else {
            guard let error = decode(ErrorNetworkRemoteResponse.self, from: data) else {
                let description = decode(ErrorDescription.self, from: data)
                throw NetworkError.invalidDataWith(description: description, data: data)
            }
            throw NetworkError.responseFailure(.fromRemote(error))
        }
        
        guard let response = decode(Response.self, from: data) else {
            throw NetworkError.invalidData
        }
        
        return response
    }
    
    private static func decode<T: Decodable>(_ response: T.Type, from data: Data) -> T? {
        return try? JSONDecoder().decode(response, from: data)
    }
    
    public static func map<T: Codable>(_ data: Data, from response: HTTPURLResponse) -> Swift.Result<T, NetworkError> {
        do {
            let result = try DENMapper<T>.map(data, from: response)
            return .success(result)
        } catch let error as NetworkError {
            return .failure(error)
        } catch {
            return .failure(.decodingError(error: error))
        }
    }
}

public struct DENMapperError {
    
    public static func map(_ error: Error) -> ErrorNetworkResponse {
        
        let defaultError = ErrorNetworkResponse(code: "9999", message: "Terjadi kesalahan")
        
        guard let mappedError = error as? NetworkError else {
            return defaultError
        }

        switch mappedError {
        case let .responseFailure(response):
            return response
        
        case let .invalidDataWith(description, data):
            return ErrorNetworkResponse(
                code: description?.code ?? "0000",
                message: description?.message ?? "Invalid data",
                data: data
            )
            
        default:
            return defaultError
        }
    }
}

fileprivate extension Int {
    func isOK() -> Bool {
        return (200...299).contains(self)
    }
}
