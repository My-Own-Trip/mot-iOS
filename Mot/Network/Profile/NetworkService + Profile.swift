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
        let response = await session.request(request).serializingDecodable(MyProfileResponse.self).response
        return try handleResponse(response, domain: .profile)
    }
    
    // MARK: FetchMyOrders
    func fetchMyOrders() async throws -> MyOrderResponse {
        let request = try ProfileRouter.getMyOrders.asURLRequest()
        let response = await session.request(request).serializingDecodable(MyOrderResponse.self).response
        return try handleResponse(response, domain: .profile)
    }
    
    // MARK: PostReviewImage
    func postReviewImage(query: ReviewImageQuery, image: Data) async throws -> PostReviewImageResponse? {
        let router = ProfileRouter.postReviewImage(query: query, data: image)
        let request = try router.asURLRequest()
        guard let multipart = router.multipart else { return nil }
        
        let response = await session.upload(multipartFormData: multipart, with: request).serializingDecodable(PostReviewImageResponse.self).response
        return try handleResponse(response, domain: .profile)
    }
    
    // MARK: PostReviewContent
    func postReviewContent(activityId: String, query: CreateReviewQuery) async throws -> ReviewResponse {
        let request = try ProfileRouter.postReviewContent(activityId: activityId, query: query).asURLRequest()
        let response = await session.request(request).serializingDecodable(ReviewResponse.self).response
        return try handleResponse(response, domain: .profile)
    }
    
    // MARK: PostProfileImage
    func postProfileImage(userId: String, image: Data) async throws -> ProfileImageResponse? {
        let router = ProfileRouter.postProfileImage(userId: userId, data: image)
        let request = try router.asURLRequest()
        guard let multipart = router.multipart else { return nil }
        
        let response = await session.upload(multipartFormData: multipart, with: request).serializingDecodable(ProfileImageResponse.self).response
        return try handleResponse(response, domain: .profile)
    }
    
    // MARK: PutProfileEdit
    func putProfileEdit(query: ProfileEditQuery) async throws -> ProfileEditResponse {
        let request = try ProfileRouter.putProfileEdit(query: query).asURLRequest()
        let response = await session.request(request).serializingDecodable(ProfileEditResponse.self).response
        return try handleResponse(response, domain: .profile)
    }
    
    // MARK: FetchReviewDetail
    func fetchReviewDetail(query: ReviewDetailQuery) async throws -> ReviewDetailResponse {
        let request = try ProfileRouter.getReviewDetail(query: query).asURLRequest()
        let response = await session.request(request).serializingDecodable(ReviewDetailResponse.self).response
        return try handleResponse(response, domain: .profile)
    }
    
    // MARK: PutReview
    func putReview(acitivityId: String, reviewId: String, query: UpdateReviewQuery) async throws -> ReviewDetailResponse {
        let request = try ProfileRouter.putReview(activityId: acitivityId, reviewId: reviewId, query: query).asURLRequest()
        let response = await session.request(request).serializingDecodable(ReviewDetailResponse.self).response
        return try handleResponse(response, domain: .profile)
    }
    
    // MARK: DeleteReview
    func deleteReview(activityId: String, reviewId: String) async throws {
        let requets = try ProfileRouter.deleteReview(activityId: activityId, reviewId: reviewId).asURLRequest()
        let response = await session.request(requets).serializingData().response
        return try handleDataResponse(response, domain: .profile)
    }
}
