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
    case postCommentOrReply(postId: String, query: CommentQuery)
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
        case .postCommentOrReply(let postId, _):
            "/posts/\(postId)/comments"
        }
    }
    
    var method: Alamofire.HTTPMethod {
        switch self {
        case .postList: .get
        case .updatePostLike: .post
        case .postDetail: .get
        case .postCommentOrReply: .post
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
        case .postCommentOrReply:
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
        case .postCommentOrReply(_, let query):
            return encoding(query)
        }
    }
    
    var header: [String: String] {
        switch self {
        case .updatePostLike:
            return Header.merge(.apiKey, .auth, .accept, .content)
        case .postCommentOrReply:
            return Header.merge(.apiKey, .auth, .accept, .content)
        default:
            return Header.merge(.apiKey, .auth, .accept)
        }
    }
}
