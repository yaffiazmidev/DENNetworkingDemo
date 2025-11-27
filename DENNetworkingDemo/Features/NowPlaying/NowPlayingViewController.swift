import UIKit

protocol NowPlayingDisplayLogic: AnyObject {
    func displayFetchedMovies(viewModel: NowPlaying.FetchMovies.ViewModel)
    func displayErrorFetchedMovies(message: String)
    func displayLoading(isLoading: Bool)
}

final class NowPlayingViewController: UITableViewController {

    var interactor: NowPlayingBusinessLogic?
    var router: NowPlayingRoutingLogic?

    private var movies: [NowPlaying.FetchMovies.ViewModel.MovieViewModel] = []
    
    init(interactor: NowPlayingBusinessLogic, router: NowPlayingRoutingLogic) {
        self.interactor = interactor
        self.router = router
        super.init(nibName: nil, bundle: nil)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
        fetchMovies()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configureUI() {
        title = "Now Playing"
        view.backgroundColor = .systemBackground
        configureTableView()
    }

    private func configureTableView() {
        tableView.rowHeight = UITableView.automaticDimension
        tableView.register(MovieTableViewCell.self,
                           forCellReuseIdentifier: MovieTableViewCell.identifier)
        refreshControl = UIRefreshControl()
        refreshControl?.addTarget(self, action: #selector(refreshMovies), for: .valueChanged)
    }

    @objc private func refreshMovies() {
        Task { await interactor?.fetchNowPlayingMovies(request: .init(page: 1)) }
    }

    private func fetchMovies() {
        Task { await interactor?.fetchNowPlayingMovies(request: .init(page: 1)) }
    }
}

extension NowPlayingViewController {
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return movies.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: MovieTableViewCell.identifier, for: indexPath) as? MovieTableViewCell else {
            return UITableViewCell()
        }

        let movie = movies[indexPath.row]
        cell.configure(with: movie)
        return cell
    }
}

extension NowPlayingViewController {
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        let movie = movies[indexPath.row]
        router?.routeToMovieDetail(movie: movie)
    }
}

extension NowPlayingViewController: NowPlayingDisplayLogic {
    func displayFetchedMovies(viewModel: NowPlaying.FetchMovies.ViewModel) {
        movies = viewModel.movies
        tableView.reloadData()
    }
    
    func displayErrorFetchedMovies(message: String) {
        showErrorAlert(message: message)
    }
    
    func displayLoading(isLoading: Bool) {
        if isLoading {
            refreshControl?.beginRefreshing()
        } else {
            refreshControl?.endRefreshing()
        }
    }

    private func showErrorAlert(message: String) {
        let alert = UIAlertController(
            title: "Error",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
