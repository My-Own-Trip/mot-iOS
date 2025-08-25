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
        case semibold = "Semibold"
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
    
    /// pretendard title1 bold
    static let boldTitle1 = Font.pretendard(type: .bold, size: 20)
    
    /// pretendard body1 regular
    static let regularBody1 = Font.pretendard(type: .regular, size: 16)
    /// pretendard body1 medium
    static let mediumBody1 = Font.pretendard(type: .medium, size: 16)
    /// pretendard body2 medium
    static let mediumBody2 = Font.pretendard(type: .medium, size: 14)
    /// pretendard body3 medium
    static let mediumBody3 = Font.pretendard(type: .medium, size: 13)
    /// pretendard bold body1
    static let boldBody1 = Font.pretendard(type: .bold, size: 16)
    /// pretendard bold body2
    static let boldBody2 = Font.pretendard(type: .bold, size: 14)
    /// pretendard bold body3
    static let boldBody3 = Font.pretendard(type: .bold, size: 13)
    
    /// pretendard caption1 regular
    static let regularCaption1 = Font.pretendard(type: .regular, size: 12)
    /// pretendard caption1 medium
    static let mediumCaption1 = Font.pretendard(type: .medium, size: 12)
    /// pretendard caption1 semibold
    static let semiboldCaption1 = Font.pretendard(type: .semibold, size: 12)
    /// pretendard cation2 regular
    static let regularCaption2 = Font.pretendard(type: .regular, size: 10)
    /// pretendard caption2 medium
    static let mediumCaption2 = Font.pretendard(type: .medium, size: 10)
    /// pretendard caption2 semibold
    static let semiboldCaption2 = Font.pretendard(type: .semibold, size: 10)
    /// pretendard caption3 medium
    static let mediumCaption3 = Font.pretendard(type: .medium, size: 8)
}
