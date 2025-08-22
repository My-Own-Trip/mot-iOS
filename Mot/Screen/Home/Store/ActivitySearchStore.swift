//
//  ActivitySearchStore.swift
//  Mot
//
//  Created by 김정윤 on 8/20/25.
//

import Foundation

final class ActivitySearchStore: MVIProtocol {
    @Published var state = State()
    
    struct State {
        var keyword = "" // 검색 키워드
        var searchList: [ActivityModel] = [] // 검색결과
        var isLoading = false // 로딩 상태
        var isSubmit = false // 엔터 눌렀는지
    }
    
    enum Intent {
        case search
        case keep(ActivityModel, idx: Int)
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .search:
            Task {
                do {
                    // 상세정보에서 keep 등록 및 해제한 경우, 검색화면으로 돌아왔을 때 실시간으로 반영해주기 위해 
                    guard !state.keyword.isEmpty else { return }
                    state.isLoading = true
                    let result = try await NetworkService.shared.searchActivityFromTitle(state.keyword).data.map { $0.toActivityModel() }
                    state.searchList = result
                    state.isSubmit = true
                    state.isLoading = false
                } catch {
                    print(error)
                }
            }
            
        case .keep(let item, let idx):
            Task {
                do {
                    let query = KeepQuery(keepStatus: !item.isKeep)
                    let result = try await NetworkService.shared.fetchKeep(query: query, activityId: item.activityID)
                    state.searchList[idx].isKeep = result.keepStatus
                } catch {
                    print(error.localizedDescription)
                }
            }
        }
    }
}
