//
//  ChatMessageRequest.swift
//  Mot
//
//  Created by 아라 on 7/31/25.
//

import Foundation

struct ChatMessageRequest: Encodable {
    let content: String?
    let files: [String]
}
