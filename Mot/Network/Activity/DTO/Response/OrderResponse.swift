//
//  OrderResponse.swift
//  Mot
//
//  Created by 김정윤 on 8/8/25.
//

import Foundation

struct OrderResponse: Decodable {
    let orderId: String
    let orderCode: String
    let totalPrice: Int
    let createdAt: String
    let updatedAt: String

    enum CodingKeys: String, CodingKey {
        case orderId = "order_id"
        case orderCode = "order_code"
        case totalPrice = "total_price"
        case createdAt
        case updatedAt
    }
}
