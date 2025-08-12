//
//  MyOrderModel.swift
//  Mot
//
//  Created by 김정윤 on 8/12/25.
//

import Foundation

// 주문내역
struct MyOrderModel: Identifiable {
    var id = UUID()
    let orderID: String
    let orderCode: String
    let totalPrice: Int
    let review: ReviewModel?
    let reservationItemName: String
    let reservationItemTime: String
    let participantCount: Int
    let activity: MyOrderedActivityModel
    let paidAt: String
    let createdAt: String
    let updatedAt: String
}

struct ReviewModel {
    let id: String
    let rating: Int
}

extension MyOrderModel {
    var reservationDateAndCategory: String {
        let formattedReservaationDate = "\(reservationItemName) \(reservationItemTime)".formattedReservationDate
        let result = formattedReservaationDate + " (\(activity.category))"
        return result
    }
}
