//
//  OrderSortType.swift
//  Mot
//
//  Created by 김정윤 on 8/12/25.
//

import Foundation

enum OrderSortType: String, CaseIterable {
    case newest
    case oldest
    
    var title: String {
        switch self {
        case .newest:
            return "예약 최신순"
        case .oldest:
            return "예약 오래된 순"
        }
    }
}
