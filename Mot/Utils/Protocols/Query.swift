//
//  Query.swift
//  Mot
//
//  Created by 아라 on 7/30/25.
//

import Foundation

protocol Query {
    var itemList: [URLQueryItem] { get }
}
