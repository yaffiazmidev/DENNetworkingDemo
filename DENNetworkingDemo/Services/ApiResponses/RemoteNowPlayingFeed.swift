//
//  RemoteNowPlayingFeed.swift
//  DENNetworkingDemo
//
//  Created by DENAZMI on 25/11/25.
//

import Foundation

struct RemoteNowPlayingFeed: Codable {
    let results: [RemoteNowPlayingItem]?
    let page: Int?
    let totalPages: Int?
    
    enum CodingKeys: String, CodingKey {
        case results
        case page
        case totalPages = "total_pages"
    }
}

struct RemoteNowPlayingItem: Codable {
    let id: Int?
    let originalTitle: String?
    var posterPath: String?
    let genreIds: [Int]?
    let releaseDate: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case originalTitle = "original_title"
        case posterPath = "poster_path"
        case genreIds = "genre_ids"
        case releaseDate = "release_date"
    }
}
