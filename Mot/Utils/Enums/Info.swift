//
//  Info.swift
//  Mot
//
//  Created by 김정윤 on 8/6/25.
//

import Foundation

enum Info {
    case age
    case height
    case people
    
    var title: String {
        switch self {
        case .age:
            return "연령제한"
        case .height:
            return "신장제한"
        case .people:
            return "최대참가인원"
        }
    }
    
    var image: String {
        switch self {
        case .age:
            return ImgName.Icon.age.rawValue
        case .height:
            return ImgName.Icon.height.rawValue
        case .people:
            return ImgName.Icon.people.rawValue
        }
    }
}
