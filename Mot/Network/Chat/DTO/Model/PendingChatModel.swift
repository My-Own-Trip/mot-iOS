//
//  PendingChatModel.swift
//  Mot
//
//  Created by 아라 on 8/23/25.
//

import Foundation

struct PendingChatModel: Hashable {
    let id: UUID
    let roomId: String
    let content: String
    let successFiles: [String]
    let failedFiles: [Data]
    
    init(id: UUID = UUID(), roomId: String, content: String, successFiles: [String] = [], failedFiles: [Data] = []) {
        self.id = id
        self.roomId = roomId
        self.content = content
        self.successFiles = successFiles
        self.failedFiles = failedFiles
    }
}

extension PendingChatModel {
    func toDB() -> PendingChat {
        return .init(
            id: id,
            roomId: roomId,
            content: content,
            successFiles: successFiles.toList(),
            failedFiles: failedFiles.toList()
        )
    }
}
