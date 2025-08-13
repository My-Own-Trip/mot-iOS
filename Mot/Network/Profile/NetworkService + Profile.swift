//
//  NetworkService + Profile.swift
//  Mot
//
//  Created by 김정윤 on 8/12/25.
//

import Foundation
import Alamofire

extension NetworkService {
    // MARK: FetchMyProfile
    func fetchMyProfile() async throws -> MyProfileResponse {
        let request = try ProfileRouter.getMyProfile.asURLRequest()
        let response = await AF.request(request).serializingDecodable(MyProfileResponse.self).response
        return try handleResponse(response, domain: .profile)
    }
    
    // MARK: FetchMyOrders
    func fetchMyOrders() async throws -> MyOrderResponse {
        let request = try ProfileRouter.getMyOrders.asURLRequest()
        let response = await AF.request(request).serializingDecodable(MyOrderResponse.self).response
        return try handleResponse(response, domain: .profile)
    }
    
    // MARK: PostReviewImage
    func postReviewImage(query: ReviewQuery, image: Data) async throws -> PostReviewImageResponse? {
        let router = ProfileRouter.postReviewImage(query: query, data: image)
        let request = try router.asURLRequest()
        guard let multipart = router.multipart else { return nil }
        
        let response = await AF.upload(multipartFormData: multipart, with: request).serializingDecodable(PostReviewImageResponse.self).response
        return try handleResponse(response, domain: .profile)
    }
}
