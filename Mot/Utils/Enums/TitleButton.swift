//
//  TitleButton.swift
//  Mot
//
//  Created by 아라 on 8/8/25.
//

import Foundation

enum TitleButton {
    case viewAll
    case sort(PostSortType)
    
    var title: String {
        switch self {
        case .viewAll: 
            return "View All"
        case .sort(let type):
            return type.rawValue
        }
    }
    
    var imageName: String? {
        switch self {
        case .viewAll:
            return nil
        case .sort:
            return ImgName.Button.sort.rawValue
        }
    }
}
