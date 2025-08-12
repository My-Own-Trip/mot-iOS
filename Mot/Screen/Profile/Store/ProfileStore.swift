//
//  ProfileStore.swift
//  Mot
//
//  Created by 김정윤 on 8/12/25.
//

import Foundation

final class ProfileStore: MVIProtocol {
    @Published var state = State()
    
    struct State {
        var profile: ProfileModel = .init(userId: "", email: "", nickname: "", profileImage: nil, phoneNum: "", introduction: "")
        var orderList: [MyOrderModel] = []
        var searchKeyword = ""
    }
    
    enum Intent {
        case viewOnAppear
        case searching(String)
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .viewOnAppear:
            Task {
                do {
                    let profile = try await NetworkService.shared.fetchMyProfile()
                    state.profile = profile.toProfileModel()
                    
                    let orderList = try await NetworkService.shared.fetchMyOrders()
                    state.orderList = orderList.data.map { $0.toMyOrderModel() }
                } catch {
                    print(error.localizedDescription)
                }
            }
            
        case .searching(let keyword):
            state.searchKeyword = keyword
        }
    }
}
