//
//  MovieEndpoint.swift
//  DENNetworkingDemo
//
//  Created by DENAZMI on 25/11/25.
//

import Foundation
import DENNetworking

enum MovieEndpoint {
    case getNowPlaying(page: Int)
    
    var urlRequest: URLRequest {
        switch self {
        case .getNowPlaying(let page):
            return URLRequest
                .path("/movie/now_playing")
                .queries([
                    "page": String(page)
                ])
                .build()
        }
    }
}
