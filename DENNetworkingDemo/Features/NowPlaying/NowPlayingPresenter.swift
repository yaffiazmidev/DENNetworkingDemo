import Foundation
import DENNetworking

@MainActor
protocol NowPlayingPresentationLogic {
    func presentFetchedMovies(response: NowPlaying.FetchMovies.Response) async
    func presentErrorFetchedMovies(error: NetworkError) async
    func presentLoading(isLoading: Bool) async
}

@MainActor
final class NowPlayingPresenter: NowPlayingPresentationLogic {
    weak var viewController: NowPlayingDisplayLogic?
    
    func presentFetchedMovies(response: NowPlaying.FetchMovies.Response) async {
       
        let movieViewModels = response.movies.map {
            NowPlaying.FetchMovies.ViewModel.MovieViewModel(
                id: $0.id,
                title: $0.title,
                releaseDate: $0.releaseDate.formatReleaseDate()
            )
        }
        
        let viewModel = NowPlaying.FetchMovies.ViewModel(
            movies: movieViewModels
        )
        
        await presentLoading(isLoading: false)
        viewController?.displayFetchedMovies(viewModel: viewModel)
    }
    
    func presentErrorFetchedMovies(error: NetworkError) async {
        await presentLoading(isLoading: false)
        viewController?.displayErrorFetchedMovies(message: error.errorDescription ?? "An unexpected error occurred")
    }
    
    func presentLoading(isLoading: Bool) async {
        viewController?.displayLoading(isLoading: isLoading)
    }
}
