//
//  NetworkService+Community.swift
//  Mot
//
//  Created by 아라 on 7/30/25.
//

import Foundation
import Alamofire

extension NetworkService {
    // MARK: FetchLocationPosts
    func fetchLocationPosts(query: LocationPostQuery) async throws -> LocationPostResponse {
        let request = try CommunityRouter.postList(query: query).asURLRequest()
        let response = await session.request(request).serializingDecodable(LocationPostResponse.self).response
        
        return try handleResponse(response, domain: .community)
    }
    
    // MARK: UpdatePostLike
    func updatePostLike(id: String, request: UpdatePostLikeRequest) async throws -> UpdatePostLikeResponse {
        let request = try CommunityRouter.updatePostLike(id, request: request).asURLRequest()
        let response = await session.request(request).serializingDecodable(UpdatePostLikeResponse.self).response
        
        return try handleResponse(response, domain: .community)
    }
    
    // MARK: FetchPostDetail
    func fetchPostDetail(postId: String) async throws -> PostDetailResponse {
        let request = try CommunityRouter.postDetail(postId: postId).asURLRequest()
        let response = await session.request(request).serializingDecodable(PostDetailResponse.self).response
        return try handleResponse(response, domain: .community)
    }
    
    // MARK: PostCommentOrReply
    func postCommentOrReply(postId: String, query: CommentQuery) async throws -> CommentResultResponse {
        let request = try CommunityRouter.postCommentOrReply(postId: postId, query: query).asURLRequest()
        let response = await session.request(request).serializingDecodable(CommentResultResponse.self).response
        return try handleResponse(response, domain: .community)
    }
}
