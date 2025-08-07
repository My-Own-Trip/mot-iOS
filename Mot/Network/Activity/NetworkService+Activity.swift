//
//  NetworkService+Activity.swift
//  Mot
//
//  Created by 아라 on 7/30/25.
//

import Foundation
import Alamofire

extension NetworkService {
    func fetchNewActivityList(country: String? = nil, category: String? = nil) async throws -> NewActivityResponse {
        let request = try ActivityRouter.newActivity(country: country, category: category).asURLRequest()
        let response = await AF.request(request).serializingDecodable(NewActivityResponse.self).response
        return try handleResponse(response, domain: .activity)
    }
    
    func searchActivityFromTitle(_ keyword: String) async throws -> ActivitySearchResponse {
        let request = try ActivityRouter.search(keyword).asURLRequest()
        let response = await AF.request(request).serializingDecodable(ActivitySearchResponse.self).response
        return try handleResponse(response, domain: .activity)
    }
    
    func fetchBannerList() async throws -> BannerResponse {
        let request = try ActivityRouter.banner.asURLRequest()
        let response = await AF.request(request).serializingDecodable(BannerResponse.self).response
        return try handleResponse(response, domain: .activity)
    }
    
    func fetchActivityList(query: ActivityQuery) async throws -> ActivityResponse {
        let request = try ActivityRouter.activity(query: query).asURLRequest()
        let response = await AF.request(request).serializingDecodable(ActivityResponse.self).response
        return try handleResponse(response, domain: .activity)
    }
}
