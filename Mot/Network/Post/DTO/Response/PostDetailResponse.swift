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

extension PostDetailResponse {
    func toPostDetailModel() -> PostDetailModel {
        return .init(postId: self.postID,
                     title: self.title,
                     content: self.content,
                     category: Category(rawValue: self.category) ?? .none,
                     country: Country(rawValue: self.country) ?? .none,
                     activityId: self.activity.id,
                     activityTitle: self.activity.title,
                     comments: self.comments.map { $0.toCommentModel() },
                     isLike: self.isLike,
                     longitude: self.geolocation.longitude,
                     latitude: self.geolocation.latitude,
                     files: self.files.map { $0.thumbURL },
                     userID: self.creator.userID,
                     nick: self.creator.nick,
                     profileImage: self.creator.profileImage,
                     createdAt: createdAt.convertedCreatedAt)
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

extension Comment {
    func toCommentModel() -> CommentModel {
        return .init(commentId: self.commentID,
                     content: self.content,
                     createdAt: self.createdAt.convertedCreatedAt,
                     userId: self.creator.userID,
                     nick: self.creator.nick,
                     profileImage: self.creator.profileImage?.thumbURL,
                     replies: self.replies.map { $0.toReplyModel() })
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

extension Reply {
    func toReplyModel() -> ReplyModel {
        return .init(commentId: self.commentID,
                     content: self.content,
                     createdAt: self.createdAt.convertedCreatedAt,
                     userId: self.creator.userID,
                     nick: self.creator.nick,
                     profileImage: self.creator.profileImage?.thumbURL)
    }
}

