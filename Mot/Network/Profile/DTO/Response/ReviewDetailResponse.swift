//
//  ReviewDetailResponse.swift
//  Mot
//
//  Created by 김정윤 on 8/18/25.
//

import Foundation

struct ReviewDetailResponse: Decodable {
    let reviewId: String
    let content: String
    let rating: Int
    let activity: OrderedActivity
    let reviewImageURLs: [String]
    
    enum CodingKeys: String, CodingKey {
        case reviewId = "review_id"
        case content
        case rating
        case activity 
        case reviewImageURLs = "review_image_urls"
    }
}

extension ReviewDetailResponse {
    func toReivewDetailModel() -> ReviewDetailModel {
        return .init(content: self.content,
                     rating: self.rating,
                     activityTitle: self.activity.title,
                     reviewImageURL: self.reviewImageURLs.first?.thumbURL)
    }
}
