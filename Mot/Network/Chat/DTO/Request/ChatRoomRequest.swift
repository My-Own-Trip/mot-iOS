//
//  ChatRoomRequest.swift
//  Mot
//
//  Created by 아라 on 7/31/25.
//

import Foundation

struct ChatRoomRequest: Encodable {
    let opponentId: String
    
    enum CodingKeys: String, CodingKey {
        case opponentId = "opponent_id"
    }
}
