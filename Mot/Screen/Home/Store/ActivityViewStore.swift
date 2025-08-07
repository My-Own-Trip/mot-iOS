//
//  ActivityViewStore.swift
//  Mot
//
//  Created by 김정윤 on 7/31/25.
//

import Foundation

final class ActivityViewStore: MVIProtocol {
    private let limit = 5
    @Published var state: State = .init()
    
    struct State {
        var currentBannerPage = 0
        var bannerList: [Banner] = []
        var navigationTitle = ""
        var isOpenedWebView = false
        var newActivityList: [ActivityModel] = []
        var activityList: [ActivityModel] = []
        var next = ""
        var isLoading: Bool = false
    }
    
    enum Intent {
        case viewOnAppear
        case openWebView
        case loadMoreActivites
//        case playVideo
//        case pauseVideo
        case keep(_ item: ActivityModel, idx: Int)
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .viewOnAppear:
            Task {
                do {
                    state.isLoading = true
                    let bannerList = try await NetworkService.shared.fetchBannerList()
                    state.bannerList = bannerList.data
                    
                    let newActivityQuery = NewActivityQuery(country: nil, category: nil)
                    let newActivityList = try await NetworkService.shared.fetchNewActivityList(query: newActivityQuery)
                    state.newActivityList = newActivityList.data.map { $0.toNewActivityModel() }
                    
                    let query = ActivityQuery(country: "", category: "", limit: limit, next: state.next)
                    let activityList = try await NetworkService.shared.fetchActivityList(query: query)
                    state.next = activityList.nextCursor
                    state.activityList = activityList.data.map { $0.toActivityModel() }
                    
                    state.isLoading = false
                } catch {
                    print(error.localizedDescription)
                }
            }
            
        case .openWebView:
            state.isOpenedWebView.toggle()
            
        case .loadMoreActivites:
            Task {
                do {
                    let query = ActivityQuery(country: "", category: "", limit: limit, next: state.next)
                    let activityList = try await NetworkService.shared.fetchActivityList(query: query)
                    state.next = activityList.nextCursor
                    state.activityList.append(contentsOf: activityList.data.map { $0.toActivityModel() })
                } catch {
                    print(error.localizedDescription)
                }
            }
                 
        case .keep(let item, let idx):
            Task {
                do {
                    let query = KeepQuery(keepStatus: !item.isKeep)
                    let result = try await NetworkService.shared.fetchKeep(query: query, activityId: item.activityID)
                    state.activityList[idx].isKeep = result.keepStatus
                } catch {
                    print(error.localizedDescription)
                }
            }
        }
    }
}
