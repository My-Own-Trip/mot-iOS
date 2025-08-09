//
//  LocationPostQuery.swift
//  Mot
//
//  Created by 아라 on 7/30/25.
//

import Foundation

struct LocationPostQuery {
    var country: String?
    var category: String?
    var longitude: Double?
    var latitude: Double?
    var maxDistance: Int?
    var limit: String?
    var next: String?
    var orderBy: PostSortType = .createdAt
}

extension LocationPostQuery: Query {
    var itemList: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let country = country, !country.isEmpty { items.append(.init(name: "country", value: country)) }
        if let category = category, !category.isEmpty { items.append(.init(name: "category", value: category)) }
        if let longitude = longitude { items.append(.init(name: "longitude", value: String(longitude))) }
        if let latitude = latitude { items.append(.init(name: "latitude", value: String(latitude))) }
        if let maxDistance = maxDistance { items.append(.init(name: "maxDistance", value: String(maxDistance))) }
        if let limit = limit { items.append(.init(name: "limit", value: limit)) }
        if let next = next { items.append(.init(name: "next", value: next)) }
        items.append(.init(name: "order_by", value: orderBy.rawValue))
        return items
    }
}
