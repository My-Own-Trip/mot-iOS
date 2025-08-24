//
//  ActivitySearchDTO.swift
//  Mot
//
//  Created by 아라 on 7/30/25.
//

import Foundation

struct ActivitySearchResponse: Decodable {
    let data: [ActivitySearch]
}

struct ActivitySearch: Decodable {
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

extension ActivitySearch {
    func toActivityModel() -> ActivityModel {
        return ActivityModel(activityID: self.activityID,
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
