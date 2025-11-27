import Foundation
import DENNetworking

protocol NowPlayingBusinessLogic {
    func fetchNowPlayingMovies(request: NowPlaying.FetchMovies.Request) async
    func fetchNowPlayingMovies2(request: NowPlaying.FetchMovies.Request) async
}

protocol NowPlayingDataStore {
    
}

final class NowPlayingInteractor: NowPlayingBusinessLogic, NowPlayingDataStore {

    private let presenter: NowPlayingPresentationLogic
    private let worker: NowPlayingWorkerProtocol
    private var currentTask: Task<Void, Never>?
    
    init(
        presenter: NowPlayingPresentationLogic,
        worker: NowPlayingWorkerProtocol
    ) {
        self.presenter = presenter
        self.worker = worker
    }

    func fetchNowPlayingMovies(request: NowPlaying.FetchMovies.Request) async {

        currentTask = Task {
            
            await presenter.presentLoading(isLoading: true)
            
            let result = await worker.fetchNowPlayingMovies(page: request.page)

            guard !Task.isCancelled else { return }

            switch result {
            case .success(let response):
                await presenter.presentFetchedMovies(response: .init(movies: response.results?.asDomainModels ?? []))
            case .failure(let error):
                await presenter.presentErrorFetchedMovies(error: error)
            }
        }
    }
    
    func fetchNowPlayingMovies2(request: NowPlaying.FetchMovies.Request) async {
        currentTask = Task {
            
            guard !Task.isCancelled else { return }
            
            await presenter.presentLoading(isLoading: true)
            
            do {
                let response = try await worker.fetchNowPlayingMovies2(page: request.page)
                await presenter.presentFetchedMovies(response: .init(movies: response.results?.asDomainModels ?? []))
            } catch {
                if let error = error as? NetworkError {
                    await presenter.presentErrorFetchedMovies(error: error)
                    return
                }
                await presenter.presentErrorFetchedMovies(error: .generic(error))
            }
        }
    }
    
    deinit {
        currentTask?.cancel()
    }
}

private extension Array where Element == RemoteNowPlayingItem {
    var asDomainModels: [Movie] {
        map { item in
            Movie(
                id: item.id ?? 0,
                title: item.originalTitle ?? "",
                releaseDate: item.releaseDate ?? ""
            )
        }
    }
}
