//
//  AppState.swift
//  Mot
//
//  Created by 아라 on 8/24/25.
//

import Foundation

final class AppState: ObservableObject {
    @Published var chatRoomPath: [ChatRoomPathItem] = []
    @Published var selectedTab: TabItem = .home
}

struct ChatRoomPathItem: Hashable {
    let roomId: String
    let nick: String
}
