import Foundation
import DENNetworking

protocol NowPlayingWorkerProtocol {
    func fetchNowPlayingMovies(
        page: Int
    ) async -> Result<RemoteNowPlayingFeed, NetworkError>
    
    func fetchNowPlayingMovies2(
        page: Int
    ) async throws -> RemoteNowPlayingFeed
}

class NowPlayingWorker {
    
    private let apiService: DENNetworkRequest

    init(apiService: DENNetworkRequest = DENNetworkService()) {
        self.apiService = apiService
    }
    
    private func performRequest<T: Codable>(
        _ request: URLRequest
    ) async -> Result<T, NetworkError> {
        do {
            let result: Result<T, NetworkError> = try await apiService.request(from: request)
            return result
        } catch let error as NetworkError {
            return .failure(error)
        } catch {
            return .failure(.generic(error))
        }
    }
}

extension NowPlayingWorker: NowPlayingWorkerProtocol {
    func fetchNowPlayingMovies(
        page: Int
    ) async -> Result<RemoteNowPlayingFeed, NetworkError> {
        let request = MovieEndpoint.getNowPlaying(page: page).urlRequest
        return await performRequest(request)
    }
    
    func fetchNowPlayingMovies2(page: Int) async throws -> RemoteNowPlayingFeed {
        let request = MovieEndpoint.getNowPlaying(page: page).urlRequest
        return try await apiService.request(from: request)
    }
}
