//
//  ActivityDetailResponse.swift
//  Mot
//
//  Created by 김정윤 on 8/6/25.
//

import Foundation

struct ActivityDetailResponse: Decodable {
    let activityId: String
    let title: String
    let country: String
    let category: String
    let thumbnails: [String]
    let geolocation: Geolocation
    let startDate: String
    let endDate: String
    let price: Price
    let tags: [String]
    let pointReward: Int
    let restrictions: Restrictions
    let description: String
    let isAdvertisement: Bool
    let isKeep: Bool
    let keepCount: Int
    let totalOrderCount: Int
    let schedule: [Schedule]
    let reservationList: [ReservationDate]
    let creator: ActivityDetailCreator
    let createdAt: String
    let updatedAt: String

    enum CodingKeys: String, CodingKey {
        case activityId = "activity_id"
        case title
        case country
        case category
        case thumbnails
        case geolocation
        case startDate = "start_date"
        case endDate = "end_date"
        case price
        case tags
        case pointReward = "point_reward"
        case restrictions
        case description
        case isAdvertisement = "is_advertisement"
        case isKeep = "is_keep"
        case keepCount = "keep_count"
        case totalOrderCount = "total_order_count"
        case schedule
        case reservationList = "reservation_list"
        case creator
        case createdAt
        case updatedAt
    }
}

struct Restrictions: Decodable {
    let minHeight: Int
    let minAge: Int
    let maxParticipants: Int

    enum CodingKeys: String, CodingKey {
        case minHeight = "min_height"
        case minAge = "min_age"
        case maxParticipants = "max_participants"
    }
}

struct Schedule: Decodable {
    let duration: String
    let description: String
}

struct ActivityDetailCreator: Decodable {
    let userId: String
    let nick: String
    let introduction: String
    let profileImage: String?

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case nick
        case introduction
        case profileImage
    }
}

extension ActivityDetailResponse {
    func toActivityDetailViewModel() -> ActivityDetailModel {
        return .init(id: self.activityId,
                     title: self.title,
                     desc: self.description, 
                     country: self.country,
                     thumbnails: self.thumbnails,
                     longitude: self.geolocation.longitude,
                     latitude: self.geolocation.latitude,
                     originalPrice: self.price.original,
                     priceFinal: self.price.priceFinal,
                     pointReward: self.pointReward,
                     totalOrderCnt: self.totalOrderCount,
                     minHeight: self.restrictions.minHeight,
                     minAge: self.restrictions.minAge,
                     maxParticipants: self.restrictions.maxParticipants,
                     keepCount: self.keepCount,
                     isKeep: self.isKeep,
                     schedule: self.schedule,
                     reservationList: self.reservationList,
                     creator: creator.toModel())
    }
}

extension ActivityDetailCreator {
    func toModel() -> ActivityCreatorModel {
        return .init(
            userId: userId,
            nick: nick,
            introduction: introduction,
            profileImage: profileImage
        )
    }
}
