//
//  ActivityQuery.swift
//  Mot
//
//  Created by 김정윤 on 8/1/25.
//

import Foundation

struct ActivityQuery: Query {
    let country: String?
    let category: String?
    let limit: Int?
    let next: String?
    
    var itemList: [URLQueryItem] {
        var items: [URLQueryItem] = []
        
        if let country, !country.isEmpty {
            items.append(URLQueryItem(name: "country", value: country))
        }
        
        if let category, !category.isEmpty {
            items.append(URLQueryItem(name: "category", value: category))
        }
        
        if let limit {
            items.append(URLQueryItem(name: "limit", value: "\(limit)"))
        }
        
        if let next, !next.isEmpty {
            items.append(URLQueryItem(name: "next", value: next))
        }
        
        return items
    }
}
