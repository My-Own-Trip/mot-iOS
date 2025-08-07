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
    case activity(query: ActivityQuery)
    case activityDetail(activityId: String)
    case keep(query: KeepQuery, activityId: String)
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
        case .activity:
            "/activities"
        case .activityDetail(let activityId):
            "/activities/\(activityId)"
        case .keep(_, let id):
            "/activities/\(id)/keep"
        }
    }
    
    var method: Alamofire.HTTPMethod {
        switch self {
        case .keep:
            return .post
        default:
            return .get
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
            
        case .activity(let query):
            var queryItems: [URLQueryItem] = []
            
            if let country = query.country {
                queryItems.append(URLQueryItem(name: "country", value: country))
            }
            if let category = query.category {
                queryItems.append(URLQueryItem(name: "category", value: category))
            }
            if let limit = query.limit {
                queryItems.append(URLQueryItem(name: "limit", value: "\(limit)"))
            }
            if let next = query.next {
                queryItems.append(URLQueryItem(name: "next", value: next))
            }

            return queryItems
            
        case .activityDetail:
            return nil
            
        case .keep:
            return nil
        }
    }
    
    var body: Data? {
        switch self {
        case .keep(let query, _):
            return encoding(query)
            
        default:
            return nil
        }
    }
    
    var header: [String: String] {
        return Header.merge(.apiKey, .auth, .accept)
    }
}
