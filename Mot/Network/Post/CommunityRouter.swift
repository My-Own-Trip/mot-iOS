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
    case updatePostLike(_ id: String, request: UpdatePostLikeRequest)
    case postDetail(postId: String)
}

extension CommunityRouter: TargetType {
    var endPoint: String {
        switch self {
        case .postList:
            "/posts/geolocation"
        case .updatePostLike(let id, _):
            "/posts/\(id)/like"
        case .postDetail(let postId):
            "/posts/\(postId)"
        }
    }
    
    var method: Alamofire.HTTPMethod {
        switch self {
        case .postList: .get
        case .updatePostLike: .post
        case .postDetail: .get
        }
    }
    
    var queryItems: [URLQueryItem]? {
        switch self {
        case .postList(let query):
            return query.itemList
        case .updatePostLike:
            return nil
        case .postDetail:
            return nil
        }
    }
    
    var body: Data? {
        switch self {
        case .postList:
            return nil
        case .updatePostLike(_, let request):
            return encoding(request)
        case .postDetail:
            return nil
        }
    }
    
    var header: [String: String] {
        switch self {
        case .updatePostLike:
            return Header.merge(.apiKey, .auth, .accept, .content)
        default:
            return Header.merge(.apiKey, .auth, .accept)
        }
    }
}
