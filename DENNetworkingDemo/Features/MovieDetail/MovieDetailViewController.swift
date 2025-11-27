import UIKit

class MovieDetailViewController: UIViewController {
    var selectedMovie: NowPlaying.FetchMovies.ViewModel.MovieViewModel? {
        didSet { updateUI() }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Movie Detail"

        setupUI()
        updateUI()
    }

    private func setupUI() {
        let label = UILabel()
        label.text = "Movie Detail View"
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        label.tag = 100 // Tag for later reference
        view.addSubview(label)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func updateUI() {
        guard isViewLoaded, let label = view.viewWithTag(100) as? UILabel else { return }

        if let movie = selectedMovie {
            label.text = "\(movie.title)\nRelease: \(movie.releaseDate)"
        } else {
            label.text = "No Movie Selected"
        }
    }
}
