//
//  PostSortType.swift
//  Mot
//
//  Created by 아라 on 8/4/25.
//

import Foundation

enum PostSortType: String, CaseIterable {
    case createdAt
    case likes
    
    var title: String {
        switch self {
        case .createdAt:
            "최신순"
        case .likes:
            "좋아요 많은 순"
        }
    }
}
