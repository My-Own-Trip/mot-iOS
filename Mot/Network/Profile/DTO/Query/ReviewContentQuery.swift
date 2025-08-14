//
//  ReviewContentQuery.swift
//  Mot
//
//  Created by 김정윤 on 8/14/25.
//

import Foundation

struct ReviewContentQuery: Codable {
    let content: String
    let rating: Int
    let reviewImageURLs: [String]
    let orderCode: String
    
    enum CodingKeys: String, CodingKey {
        case content
        case rating
        case reviewImageURLs = "review_image_urls"
        case orderCode = "order_code"
    }
}
