//
//  PostDetailResponse.swift
//  Mot
//
//  Created by 김정윤 on 8/20/25.
//

import Foundation

struct PostDetailResponse: Decodable {
    let postID: String
    let country: String
    let category: String
    let title: String
    let content: String
    let activity: PostActivity
    let geolocation: Geolocation
    let creator: Creator
    let files: [String]
    let isLike: Bool
    let likeCount: Int
    let comments: [Comment]
    let createdAt: String
    let updatedAt: String
    
    enum CodingKeys: String, CodingKey {
        case postID = "post_id"
        case country
        case category
        case title
        case content
        case activity
        case geolocation
        case creator
        case files
        case isLike = "is_like"
        case likeCount = "like_count"
        case comments, createdAt, updatedAt
    }
}

struct Comment: Decodable {
    let commentID: String
    let content: String
    let createdAt: String
    let creator: Creator
    let replies: [Reply]
    
    enum CodingKeys: String, CodingKey {
        case commentID = "comment_id"
        case content, createdAt, creator, replies
    }
}

struct Reply: Decodable {
    let commentID: String
    let content: String
    let createdAt: String
    let creator: Creator
    
    enum CodingKeys: String, CodingKey {
        case commentID = "comment_id"
        case content, createdAt, creator
    }
}

