//
//  CommentResultResponse.swift
//  Mot
//
//  Created by 김정윤 on 8/21/25.
//

import Foundation

struct CommentResultResponse: Decodable {
    let commentId: String
    let content: String
    let createdAt: String
    let creator: Creator
    
    enum CodingKeys: String, CodingKey {
        case commentId = "comment_id"
        case content
        case createdAt
        case creator
    }
}

extension CommentResultResponse {
    func toCommentModel() -> CommentModel {
        return .init(commentId: self.commentId,
                     content: self.content,
                     createdAt: self.createdAt.convertedCreatedAt,
                     userId: self.creator.userID,
                     nick: self.creator.nick,
                     profileImage: self.creator.profileImage?.thumbURL,
                     replies: [])
    }
}
