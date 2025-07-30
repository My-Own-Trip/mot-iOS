//
//  PostRouter.swift
//  Mot
//
//  Created by 아라 on 7/30/25.
//

import Foundation
import Alamofire

enum CommunityRouter {
    case postList(query: LocationPostQuery)
    case postLike(_ id: String)
}

extension CommunityRouter: TargetType {
    var endPoint: String {
        switch self {
        case .postList:
            "/posts/geolocation"
        case .postLike(let id):
            "/posts/\(id)/like"
        }
    }
    
    var method: Alamofire.HTTPMethod {
        switch self {
        case .postList: .get
        case .postLike: .post
        }
    }
    
    var queryItems: [URLQueryItem]? {
        switch self {
        case .postList(let query):
            return query.itemList
        case .postLike(let keyword):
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
