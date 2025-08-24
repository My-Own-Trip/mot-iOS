//
//  NetworkService+Activity.swift
//  Mot
//
//  Created by 아라 on 7/30/25.
//

import Foundation
import Alamofire

extension NetworkService {
    // MARK: 새로운 액티빅티 리스트
    func fetchNewActivityList(query: NewActivityQuery) async throws -> NewActivityResponse {
        let request = try ActivityRouter.newActivity(query: query).asURLRequest()
        let response = await session.request(request).serializingDecodable(NewActivityResponse.self).response
        return try handleResponse(response, domain: .activity)
    }
    
    // MARK: 액티빅티 제목으로 검색
    func searchActivityFromTitle(_ keyword: String) async throws -> ActivitySearchResponse {
        let request = try ActivityRouter.search(keyword).asURLRequest()
        let response = await session.request(request).serializingDecodable(ActivitySearchResponse.self).response
        return try handleResponse(response, domain: .activity)
    }
    
    // MARK: 액티빅티뷰 내 배너
    func fetchBannerList() async throws -> BannerResponse {
        let request = try ActivityRouter.banner.asURLRequest()
        let response = await session.request(request).serializingDecodable(BannerResponse.self).response
        return try handleResponse(response, domain: .activity)
    }
    
    // MARK: 액티빅티 목록
    func fetchActivityList(query: ActivityQuery) async throws -> ActivityResponse {
        let request = try ActivityRouter.activity(query: query).asURLRequest()
        let response = await session.request(request).serializingDecodable(ActivityResponse.self).response
        return try handleResponse(response, domain: .activity)
    }
    
    // MARK: 액티빅티 상세
    func fetchActivityDetail(activityId: String) async throws -> ActivityDetailResponse {
        let request = try ActivityRouter.activityDetail(activityId: activityId).asURLRequest()
        let response = await session.request(request).serializingDecodable(ActivityDetailResponse.self).response
        return try handleResponse(response, domain: .activity)
    }
    
    // MARK: keep 등록 및 해제
    func fetchKeep(query: KeepQuery, activityId: String) async throws -> KeepResponse {
        let request = try ActivityRouter.keep(query: query, activityId: activityId).asURLRequest()
        let response = await session.request(request).serializingDecodable(KeepResponse.self).response
        return try handleResponse(response, domain: .activity)
    }
    
    // MARK: 주문 생성
    func fetchOrder(query: PayQuery) async throws -> OrderResponse {
        let request = try ActivityRouter.pay(query: query).asURLRequest()
        let response = await session.request(request).serializingDecodable(OrderResponse.self).response
        return try handleResponse(response, domain: .activity)
    }
    
    // MARK: 결제 검증
    func validateOrder(query: ValidatePaymentQuery) async throws -> ValidationResponse {
        let request = try ActivityRouter.validateOrder(query: query).asURLRequest()
        let response = await session.request(request).serializingDecodable(ValidationResponse.self).response
        return try handleResponse(response, domain: .activity)
    }
    
    // MARK: 별점 조회
    func fetchReviewRate(activityId: String) async throws -> ReviewRateResponse {
        let request = try ActivityRouter.getReviewRating(activityId: activityId).asURLRequest()
        let response = await session.request(request).serializingDecodable(ReviewRateResponse.self).response
        return try handleResponse(response, domain: .activity)
    }
}
