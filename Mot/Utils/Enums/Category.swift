//
//  Category.swift
//  Mot
//
//  Created by 아라 on 8/4/25.
//

import Foundation

enum Category: String, CaseIterable {
    case none = ""
    case sightseeing = "관광"
    case tour = "투어"
    case package = "패키지"
    case exciting = "익사이팅"
    case experience = "체험"
    case random = "랜덤"
    
    var navigationTitle: String {
        switch self {
        case .none:
            ""
        case .sightseeing:
            "SIGHTSEEING"
        case .tour:
            "TOUR"
        case .package:
            "PACKAGE"
        case .exciting:
            "EXCITING"
        case .experience:
            "EXPERIENCE"
        case .random:
            "RANDOM"
        }
    }
}
