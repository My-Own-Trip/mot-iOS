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
        var top3CategoryName: [String] = []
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
                    
                    let categoryList = state.orderList.map { $0.activity.category }
                    state.top3CategoryName = getCategoryTop3(categoryList)
                } catch {
                    print(error)
                }
            }
            
        case .searching(let keyword):
            state.searchKeyword = keyword
        }
    }
}

extension ProfileStore {
    // MARK: GetCategoryTop3
    func getCategoryTop3(_ categoryList: [String]) -> [String] {
        var dict: [String: Int] = [:]
        
        for category in categoryList {
            dict[category, default: 0] += 1
        }
        
        let sortedArray = dict.sorted { $0.value > $1.value }
        let result = sortedArray.prefix(3).map(\.key)
        
        return result
    }
}
