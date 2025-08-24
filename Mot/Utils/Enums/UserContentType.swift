//
//  UserContentType.swift
//  Mot
//
//  Created by 김정윤 on 8/20/25.
//

import Foundation

enum UserContentType {
    case postMain
    case postDetail
    
    var buttonFilledImage: String {
        switch self {
        case .postMain:
            return ImgName.Button.scrapFill.rawValue
        case .postDetail:
            return "ellipsis"
        }
    }
    
    var buttonEmptyImage: String {
        switch self {
        case .postMain:
            return ImgName.Button.scrapEmpty.rawValue
        case .postDetail:
            return "ellipsis"
        }
    }
}
