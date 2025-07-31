//
//  ActivityViewStore.swift
//  Mot
//
//  Created by 김정윤 on 7/31/25.
//

import Foundation

final class ActivityViewStore: MVIProtocol {
    @Published var state: State = .init()
    
    struct State {
        var currentBannerPage = 0
        var bannerList: [Banner] = []
        var navigationTitle = ""
    }
    
    enum Intent {
        case viewOnAppear
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .viewOnAppear:
            Task {
                do {
                    let result = try await NetworkService.shared.fetchBannerList()
                    await MainActor.run { // 🧐 MainActor로 감싸는게 좋을까?
                        state.bannerList = result.data
                    }
                } catch {
                    print(error.localizedDescription)
                }
            }
        }
    }
}
