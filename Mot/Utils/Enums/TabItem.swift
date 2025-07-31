//
//  TabItem.swift
//  Mot
//
//  Created by 김정윤 on 7/30/25.
//

import Foundation

// MARK: 탭바 내 선택항목 
enum TabItem: CaseIterable {
    case home
    case community
    case chat
    case profile
    
    // 선택 이미지
    var selectedImage: String {
        switch self {
        case .home:
            return ImgName.TabBar.homeFill.rawValue
        case .community:
            return ImgName.TabBar.communityFill.rawValue
        case .chat:
            return ImgName.TabBar.chatFill.rawValue
        case .profile:
            return ImgName.TabBar.profileFill.rawValue
        }
    }
    
    // 미선택 이미지
    var unselectedImage: String {
        switch self {
        case .home:
            return ImgName.TabBar.homeEmpty.rawValue
        case .community:
            return ImgName.TabBar.communityEmpty.rawValue
        case .chat:
            return ImgName.TabBar.chatEmpty.rawValue
        case .profile:
            return ImgName.TabBar.profileEmpty.rawValue
        }
    }
}
