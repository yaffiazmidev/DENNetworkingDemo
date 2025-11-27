import UIKit
import DENNetworking

protocol NowPlayingRoutingLogic {
    func routeToMovieDetail(movie: NowPlaying.FetchMovies.ViewModel.MovieViewModel)
}

class NowPlayingRouter: NSObject, NowPlayingRoutingLogic {

    weak var viewController: UIViewController?

    func routeToMovieDetail(movie: NowPlaying.FetchMovies.ViewModel.MovieViewModel) {
        let destinationVC = MovieDetailViewController()
        destinationVC.selectedMovie = movie
        viewController?.navigationController?.pushViewController(destinationVC, animated: true)
    }
}
