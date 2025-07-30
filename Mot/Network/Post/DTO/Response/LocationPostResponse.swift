//
//  LocationPostResponse.swift
//  Mot
//
//  Created by 아라 on 7/30/25.
//

import Foundation

struct LocationPostResponse: Decodable {
    let data: [LocationPost]
    let nextCursor: String

    enum CodingKeys: String, CodingKey {
        case data
        case nextCursor = "next_cursor"
    }
}

struct LocationPost: Decodable {
    let postID, country, category, title: String
    let content: String
    let activity: PostActivity
    let geolocation: Geolocation
    let creator: Creator
    let files: [String]
    let isLike: Bool
    let likeCount: Int
    let createdAt, updatedAt: String

    enum CodingKeys: String, CodingKey {
        case postID = "post_id"
        case country, category, title, content, activity, geolocation, creator, files
        case isLike = "is_like"
        case likeCount = "like_count"
        case createdAt, updatedAt
    }
}

struct PostActivity: Decodable {
    let id, title, country, category: String
    let thumbnails: [String]
    let geolocation: Geolocation
    let price: Price
    let tags: [String]
    let pointReward: Int
    let isAdvertisement, isKeep: Bool
    let keepCount: Int

    enum CodingKeys: String, CodingKey {
        case id
        case title, country, category, thumbnails, geolocation, price, tags
        case pointReward = "point_reward"
        case isAdvertisement = "is_advertisement"
        case isKeep = "is_keep"
        case keepCount = "keep_count"
    }
}

struct Creator: Codable {
    let userID, nick: String
    let profileImage, introduction: String?

    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case nick, profileImage, introduction
    }
}
