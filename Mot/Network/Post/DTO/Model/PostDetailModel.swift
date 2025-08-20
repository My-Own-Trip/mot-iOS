//
//  PostDetailModel.swift
//  Mot
//
//  Created by 김정윤 on 8/20/25.
//

import Foundation

struct PostDetailModel: Hashable {
    let postId: String
    let title: String
    let content: String
    let category: Category
    let country: Country
    let activityId: String
    let activityTitle: String
    let comments: [CommentModel]
    var isLike: Bool
    let longitude, latitude: Double
    let files: [URL?]
    let userID, nick: String
    let profileImage: String?
    let createdAt: String
}

struct CommentModel: Hashable {
    let commentId: String
    let content: String
    let createdAt: String
    let userId: String
    let nick: String
    let profileImage: URL?
    let replies: [ReplyModel]
}

struct ReplyModel: Hashable {
    let commentId: String
    let content: String
    let createdAt: String
    let userId: String
    let nick: String
    let profileImage: URL?
}
