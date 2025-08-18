//
//  UpdateReviewQuery.swift
//  Mot
//
//  Created by 김정윤 on 8/18/25.
//

import Foundation

struct UpdateReviewQuery: Codable {
    let content: String
    let rating: Int
    let reviewImageURLs: [String?]
   
    enum CodingKeys: String, CodingKey {
        case content
        case rating
        case reviewImageURLs = "review_image_urls"
    }
}
