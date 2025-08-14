//
//  TitleButton.swift
//  Mot
//
//  Created by 아라 on 8/8/25.
//

import Foundation

enum TitleButton {
    case viewAll
    case sortPost(PostSortType)
    case sortOrder(OrderSortType)
    
    var title: String {
        switch self {
        case .viewAll: 
            return "View All"
        case .sortPost(let type):
            return type.title
        case .sortOrder(let type):
            return type.title
        }
    }
    
    var imageName: String? {
        switch self {
        case .viewAll:
            return nil
        case .sortPost, .sortOrder:
            return ImgName.Button.sort.rawValue
        }
    }
}
