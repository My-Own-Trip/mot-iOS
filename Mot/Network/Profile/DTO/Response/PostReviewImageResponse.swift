//
//  PostReviewImageResponse.swift
//  Mot
//
//  Created by 김정윤 on 8/14/25.
//

import Foundation

struct PostReviewImageResponse: Decodable {
    let reviewImageURLs: [String]
    
    enum CodingKeys: String, CodingKey {
        case reviewImageURLs = "review_image_urls"
    }
}
