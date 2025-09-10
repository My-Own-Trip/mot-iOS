//
//  ActivitySearchStore.swift
//  Mot
//
//  Created by 김정윤 on 8/20/25.
//

import Foundation

final class ActivitySearchStore: MVIProtocol {
    @Published var state = State(
        keyword: "",
        searchList: [],
        isLoading: false,
        isSubmit: false
    )
    
    struct State {
        let keyword: String // 검색 키워드
        let searchList: [ActivityModel] // 검색결과
        let isLoading: Bool // 로딩 상태
        let isSubmit: Bool // 엔터 눌렀는지
    }
    
    enum Intent {
        case search
        case keep(ActivityModel, idx: Int)
        case changedKeyword(String)
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .search:
            Task {
                do {
                    guard !state.keyword.isEmpty else { return }
                    
                    // 로딩 시작
                    state = State(
                        keyword: state.keyword,
                        searchList: state.searchList,
                        isLoading: true,
                        isSubmit: state.isSubmit
                    )
                    
                    // 상세정보에서 keep 등록 및 해제한 경우,
                    // 검색화면으로 돌아왔을 때 실시간으로 반영해주기 위해
                    let result = try await NetworkService.shared
                        .searchActivityFromTitle(state.keyword)
                        .data
                        .map { $0.toActivityModel() }
                    
                    // 검색 완료
                    state = State(
                        keyword: state.keyword,
                        searchList: result,
                        isLoading: false,
                        isSubmit: true
                    )
                    
                } catch {
                    print(error)
                }
            }
            
        case .keep(let item, let idx):
            Task {
                do {
                    let query = KeepQuery(keepStatus: !item.isKeep)
                    let result = try await NetworkService.shared.fetchKeep(
                        query: query,
                        activityId: item.activityID
                    )
                    
                    var updatedList = state.searchList
                    updatedList[idx].isKeep = result.keepStatus
                    
                    state = State(
                        keyword: state.keyword,
                        searchList: updatedList,
                        isLoading: state.isLoading,
                        isSubmit: state.isSubmit
                    )
                    
                } catch {
                    print(error.localizedDescription)
                }
            }
            
        case .changedKeyword(let keyword):
            state = State(keyword: keyword,
                          searchList: state.searchList,
                          isLoading: state.isLoading,
                          isSubmit: state.isSubmit)
        }
    }
}
