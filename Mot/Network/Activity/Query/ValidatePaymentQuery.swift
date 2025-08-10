//
//  ValidatePaymentQuery.swift
//  Mot
//
//  Created by 김정윤 on 8/9/25.
//

import Foundation

struct ValidatePaymentQuery: Encodable {
    let impUID: String
    
    enum CodingKeys: String, CodingKey {
        case impUID = "imp_uid"
    }
}
