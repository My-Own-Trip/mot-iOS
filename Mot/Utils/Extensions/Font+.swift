//
//  Font+.swift
//  Mot
//
//  Created by 아라 on 7/29/25.
//

import SwiftUI

extension Font {
    private enum FontWeight: String {
        case bold = "Bold"
        case medium = "Medium"
        case regular = "Regualr"
    }
    
    enum FontType {
        case pretendard
        case paperlogy
    }
    
    private static func pretendard(type: FontWeight, size: CGFloat) -> Font? {
        return .custom("Pretendard-" + type.rawValue, size: size)
    }
    
    private static func paperlogy(size: CGFloat) -> Font? {
        return .custom("Paperlogy-9Black", size: size)
    }
}

extension Font {
    /// paperlogy title1
    static let title1 = Font.paperlogy(size: 26)
    /// paperlogy body1
    static let title2 = Font.paperlogy(size: 22)
    /// paperlogy caption1
    static let subTitle = Font.paperlogy(size: 14)
    
    /// pretendard title3
    static let title3 = Font.pretendard(type: .bold, size: 20)
    /// pretendard title4
    static let title4 = Font.pretendard(type: .bold, size: 17)
    /// pretendard title5
    static let title5 = Font.pretendard(type: .bold, size: 15)
    
    /// pretendard body1
    static let body1 = Font.pretendard(type: .medium, size: 16)
    /// pretendard body2
    static let body2 = Font.pretendard(type: .medium, size: 14)
    /// pretendard body3
    static let body3 = Font.pretendard(type: .medium, size: 13)
    
    /// pretendard caption1
    static let caption1 = Font.pretendard(type: .medium, size: 12)
    /// pretendard caption2
    static let caption2 = Font.pretendard(type: .medium, size: 10)
    /// pretendard caption3
    static let caption3 = Font.pretendard(type: .medium, size: 8)
}
