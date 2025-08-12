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
        var profile: ProfileModel = .init(userId: "", email: "",
                                          nickname: "", profileImage: nil,
                                          phoneNum: "", introduction: "") // 사용자 프로필
        var orderList: [MyOrderModel] = [] // 예약내역
        var searchKeyword = "" // 액티빅티 검색어
        var top3CategoryName: [String] = [] // 많이 예약한 상위 3개 카테고리명
        var totalAmount = "" // 누적 결제금
        var totalPoint = "" // 누적 적립 포인트
        var orderSortType: OrderSortType = .newest // 현재 예약내역 정렬 타입(기본: 예약 최신순)
    }
    
    enum Intent {
        case viewOnAppear
        case searching(String)
        case sortOrder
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
                    
                    let totalAmount = orderList.data.map { $0.totalPrice }.reduce(0, +).formatted()
                    state.totalAmount = totalAmount + "원"
                    let totalPoint = orderList.data.map { $0.activity.pointReward }.reduce(0, +).formatted()
                    state.totalPoint =  totalPoint + "P"
                } catch {
                    print(error)
                }
            }
            
        case .searching(let keyword):
            state.searchKeyword = keyword
            
        case .sortOrder:
            state.orderSortType = state.orderSortType == .newest ? .oldest : .newest
            state.orderList.reverse()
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
