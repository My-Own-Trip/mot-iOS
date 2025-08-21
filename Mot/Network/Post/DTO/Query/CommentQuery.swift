//
//  CommentQuery.swift
//  Mot
//
//  Created by 김정윤 on 8/21/25.
//

import Foundation

struct CommentQuery: Encodable {
    var parentCommentId: String?
    var content: String
    
    enum CodingKeys: String, CodingKey {
        case parentCommentId = "parent_comment_id"
        case content
    }
}
