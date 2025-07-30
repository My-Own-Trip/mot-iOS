//
//  NetworkService+Community.swift
//  Mot
//
//  Created by 아라 on 7/30/25.
//

import Foundation
import Alamofire

extension NetworkService {
    func fetchLocationPosts(query: LocationPostQuery) async throws -> LocationPostResponse {
        let request = try CommunityRouter.postList(query: query).asURLRequest()
        let response = await AF.request(request).serializingDecodable(LocationPostResponse.self).response
        print(response)
        return try handleResponse(response, domain: .community)
    }
    
    func updatePostLike(id: String, request: UpdatePostLikeRequest) async throws -> UpdatePostLikeResponse {
        let request = try CommunityRouter.updatePostLike(id, request: request).asURLRequest()
        let response = await AF.request(request).serializingDecodable(UpdatePostLikeResponse.self).response
        print(response)
        return try handleResponse(response, domain: .community)
    }
}
