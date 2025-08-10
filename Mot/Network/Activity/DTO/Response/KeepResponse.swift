//
//  KeepResponse.swift
//  Mot
//
//  Created by 김정윤 on 8/7/25.
//

import Foundation

struct KeepResponse: Decodable {
    let keepStatus: Bool
    
    enum CodingKeys: String, CodingKey {
        case keepStatus = "keep_status"
    }
}
