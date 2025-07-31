//
//  ActivityRouter.swift
//  Mot
//
//  Created by 아라 on 7/30/25.
//

import Foundation
import Alamofire

enum ActivityRouter {
    case newActivity(country: String?, category: String?)
    case search(_ keyword: String)
    case banner
}

extension ActivityRouter: TargetType {
    var endPoint: String {
        switch self {
        case .newActivity:
            "/activities/new"
        case .search:
            "/activities/search"
        case .banner:
            "/banners/main"
        }
    }
    
    var method: Alamofire.HTTPMethod {
        switch self {
        default: .get
        }
    }
    
    var queryItems: [URLQueryItem]? {
        switch self {
        case .newActivity(let country, let category):
            var query: [URLQueryItem] = []
            
            if let country {
                query.append(URLQueryItem(name: "country", value: country))
            }
            if let category {
                query.append(URLQueryItem(name: "category", value: category))
            }
            
            return query.isEmpty ? nil : query
        case .search(let keyword):
            return [URLQueryItem(name: "title", value: keyword)]
        case .banner:
            return nil
        }
    }
    
    var body: Data? {
        switch self {
        default: nil
        }
    }
    
    var header: [String: String] {
        return Header.merge(.apiKey, .auth, .accept)
    }
}
