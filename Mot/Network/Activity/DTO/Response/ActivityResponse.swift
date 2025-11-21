//
//  ActivityResponse.swift
//  Mot
//
//  Created by 김정윤 on 8/1/25.
//

import Foundation

struct ActivityResponse: Decodable {
    let data: [ActivityResponseDetail]
    let nextCursor: String
    
    enum CodingKeys: String, CodingKey {
        case data
        case nextCursor = "next_cursor"
    }
}

struct ActivityResponseDetail: Decodable {
    let activityID, title, country, category: String
    let thumbnails: [String]
    let geolocation: Geolocation
    let price: Price
    let tags: [String]
    let pointReward: Int
    let isAdvertisement, isKeep: Bool
    let keepCount: Int

    enum CodingKeys: String, CodingKey {
        case activityID = "activity_id"
        case title, country, category, thumbnails, geolocation, price, tags
        case pointReward = "point_reward"
        case isAdvertisement = "is_advertisement"
        case isKeep = "is_keep"
        case keepCount = "keep_count"
    }
}

extension ActivityResponseDetail {
    func toActivityModel() -> ActivityModel {
        return .init(activityID: self.activityID,
                     title: self.title,
                     country: self.country,
                     category: self.category,
                     thumbnails: self.thumbnails,
                     longitude: self.geolocation.longitude,
                     latitude: self.geolocation.latitude,
                     originalPrice: self.price.original,
                     priceFinal: self.price.priceFinal,
                     tags: self.tags,
                     pointReward: self.pointReward,
                     isAdvertisement: self.isAdvertisement,
                     isKeep: self.isKeep,
                     keepCount: self.keepCount)
    }
}
