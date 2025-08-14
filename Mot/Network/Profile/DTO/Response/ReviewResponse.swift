//
//  ReviewResponse.swift
//  Mot
//
//  Created by 김정윤 on 8/14/25.
//

import Foundation

struct ReviewResponse: Decodable {
    let reviewId: String
    let content: String
    let rating: Int
    let activity: OrderActivity
    let reviewImageURLs: [String]
    let reservationItemName: String
    let reservationItemTime: String
    let creator: Creator
    let createdAt: String
    let updatedAt: String
    
    enum CodingKeys: String, CodingKey {
        case reviewId = "review_id"
        case content
        case rating
        case activity
        case reviewImageURLs = "review_image_urls"
        case reservationItemName = "reservation_item_name"
        case reservationItemTime = "reservation_item_time"
        case creator
        case createdAt
        case updatedAt
    }
}
