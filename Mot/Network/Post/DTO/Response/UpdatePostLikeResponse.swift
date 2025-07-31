//
//  UpdatePostLikeResponse.swift
//  Mot
//
//  Created by 아라 on 7/30/25.
//

import Foundation


struct UpdatePostLikeResponse: Decodable {
    let likeStatus: Bool
    
    enum CodingKeys: String, CodingKey {
        case likeStatus = "like_status"
    }
}
