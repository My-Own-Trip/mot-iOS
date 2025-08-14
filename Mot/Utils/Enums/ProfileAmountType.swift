//
//  ProfileAmountType.swift
//  Mot
//
//  Created by 김정윤 on 8/11/25.
//

import Foundation

enum ProfileAmountType {
    case totalAmount
    case totalPoint
    
    var title: String {
        switch self {
        case .totalAmount:
            return "총 사용 금액"
        case .totalPoint:
            return "누적 적립 포인트"
        }
    }
}
