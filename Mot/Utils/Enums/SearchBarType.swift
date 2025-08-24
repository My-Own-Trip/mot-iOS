//
//  SearchBarType.swift
//  Mot
//
//  Created by 김정윤 on 8/20/25.
//

import SwiftUI

enum SearchBarType {
    case activity
    case post
    case profile 
    
    var placeholder: String {
        switch self {
        case .activity:
            return "제목으로 액티빅티를 검색해보세요"
        case .post:
            return "제목으로 게시글을 검색해보세요"
        case .profile:
            return "내 액티빅티를 검색해보세요"
        }
    }
    var bgColor: Color {
        switch self {
        case .activity:
            return .gray15
        case .post:
            return .gray15
        case .profile:
            return .white
        }
    }
}
