//
//  MyOrderResponse.swift
//  Mot
//
//  Created by 김정윤 on 8/12/25.
//

import Foundation

struct MyOrderResponse: Decodable {
    let data: [Order]
}

// MARK: - Order
struct Order: Decodable {
    let orderId: String
    let orderCode: String
    let totalPrice: Int
    let review: Review?
    let reservationItemName: String
    let reservationItemTime: String
    let participantCount: Int
    let activity: OrderedActivity
    let paidAt: String
    let createdAt: String
    let updatedAt: String
    
    enum CodingKeys: String, CodingKey {
        case orderId = "order_id"
        case orderCode = "order_code"
        case totalPrice = "total_price"
        case review
        case reservationItemName = "reservation_item_name"
        case reservationItemTime = "reservation_item_time"
        case participantCount = "participant_count"
        case activity
        case paidAt
        case createdAt
        case updatedAt
    }
}

extension Order {
    func toMyOrderModel() -> MyOrderModel {
        return MyOrderModel(orderID: self.orderId,
                            orderCode: self.orderCode,
                            totalPrice: self.totalPrice,
                            review: self.review?.toReviewModel(),
                            reservationItemName: self.reservationItemName,
                            reservationItemTime: self.reservationItemTime,
                            participantCount: self.participantCount,
                            activity: self.activity.toMyOrderedActivityModel(),
                            paidAt: self.paidAt,
                            createdAt: self.createdAt,
                            updatedAt: self.updatedAt)
    }
}

// MARK: - Review
struct Review: Decodable {
    let id: String
    let rating: Int
}

extension Review {
    func toReviewModel() -> ReviewModel {
        return ReviewModel(id: self.id,
                           rating: self.rating)
    }
}

// MARK: - OrderedActivity
struct OrderedActivity: Decodable {
    let activityID: String
    let title: String
    let country: String
    let category: String
    let thumbnails: [String]
    let geolocation: Geolocation
    let price: Price
    let tags: [String]
    let pointReward: Int
    
    enum CodingKeys: String, CodingKey {
        case activityID = "id"
        case title
        case country
        case category
        case thumbnails
        case geolocation
        case price
        case tags
        case pointReward = "point_reward"
    }
}

extension OrderedActivity {
    func toMyOrderedActivityModel() -> MyOrderedActivityModel {
        return MyOrderedActivityModel(activityID: self.activityID,
                                      title: self.title,
                                      country: self.country,
                                      category: self.category,
                                      thumbnail: self.thumbnails.first?.thumbURL,
                                      isVideo: self.thumbnails.first?.isVideo ?? false,
                                      price: self.price.priceFinal,
                                      pointReward: self.pointReward)
    }
}
