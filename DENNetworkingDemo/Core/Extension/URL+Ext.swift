import Foundation

extension URL {
    static var baseURL: URL {
        return URL(string: "https://api.themoviedb.org/3")!
    }
    
    static var imageBaseURL: URL {
        return URL(string: "https://image.tmdb.org")!
    }
}

extension URL {
    static func makeImageURL(imagePath: String, width: Int) -> URL {
        let sizes = [92, 154, 185, 342, 500, 780]
        let closestWidth = sizes
            .enumerated()
            .min { abs($0.1 - width) < abs($1.1 - width) }?
            .element ?? sizes.first!
        
        return .imageBaseURL
            .appendingPathComponent("t/p")
            .appendingPathComponent("w\(closestWidth)")
            .appendingPathComponent(imagePath)
    }
}
