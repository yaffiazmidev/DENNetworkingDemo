import Foundation

// MARK: - Now Playing Models
struct NowPlaying {

    // MARK: - Fetch Movies
    struct FetchMovies {
        struct Request {
            let page: Int
        }

        struct Response {
            let movies: [Movie]
        }

        struct ViewModel {
            let movies: [MovieViewModel]

            struct MovieViewModel {
                let id: Int
                let title: String
                let releaseDate: String
            }
        }
    }
}

struct Movie {
    let id: Int
    let title: String
    let releaseDate: String
}
