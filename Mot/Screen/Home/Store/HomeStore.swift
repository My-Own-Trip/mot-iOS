//
//  HomeStore.swift
//  Mot
//
//  Created by 아라 on 8/4/25.
//

import Foundation
import Combine

final class HomeStore: MVIProtocol {
    @Published var state = State()
    
    private var nextPostId: String = ""
    private var isFetchNext: Bool = false
    private let minValue: CGFloat = 100
    private let maxValue: CGFloat = 5000
    private let step: CGFloat = 100
    private let limit = 5
    
    struct State {
        var isLoading = false
        var newActivityList: [NewActivityModel] = []
        var activityList: [ActivityModel] = []
        var isOpenCountryList = false
        
        var currentCategory: Category = .none
        var currentCountry: Country = .none
        var next = ""
       
        var currentActivityIndex: Int = 1
        var dragOffset: CGFloat = 0
        var isDragging = false
        var itemForDetail: NewActivityModel? = nil
    }
    
    enum Intent {
        case onAppear
        case countryToggleBtnTapped
        case selectedCountry(Country)
        case selectedCategory(Category)
        case dragActivity(CGFloat)
        case updateActivityIndex(Int)
        case keep(_ item: ActivityModel, idx: Int)
        case loadMoreActivites
        case startDrag
        case stopDrag
        case tappedNewActivityView(NewActivityModel)
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .onAppear:
            fetchAllActivityItems(.initialView)
            state.itemForDetail = nil
            
        case .countryToggleBtnTapped:
            state.isOpenCountryList.toggle()
            
        case .selectedCountry(let country):
            state.activityList.removeAll()
            if country == state.currentCountry {
                state.currentCountry = .none
            } else {
                state.currentCountry = country
            }
            fetchAllActivityItems(.filter)
            
        case .selectedCategory(let category):
            state.activityList.removeAll()
            state.currentCategory = state.currentCategory == category ? .none : category
            fetchAllActivityItems(.filter)
            
        case .dragActivity(let value):
            state.dragOffset = value
            
        case .updateActivityIndex(let index):
            state.currentActivityIndex = index
            
        case .keep(let item, let idx):
            fetchKeep(item: item, idx: idx)
            
        case .loadMoreActivites:
            guard state.next != "0" else { return }
            fetchMoreActivityList()
            
        case .startDrag:
            state.isDragging = true
            
        case .stopDrag:
            state.isDragging = false
            
        case .tappedNewActivityView(let item):
            state.itemForDetail = item
        }
    }
}

extension HomeStore {
    // MARK: FetchAllActivityItems
    private func fetchAllActivityItems(_ fetchCase: FetchCase) {
        Task {
            if fetchCase == .initialView { // 첫뷰 로드시 로딩뷰 보이게
                state.isLoading = true // 로딩 시작
                await fetchNewActvitiyList()
                await fetchActivityList()
                state.isLoading = false  // 로딩 끝
            } else { // 필터링했을 때 로딩뷰 안 보이게
                await fetchNewActvitiyList()
                await fetchActivityList()
            }
        }
    }
    
    // MARK: FetchNewActivityList
    private func fetchNewActvitiyList() async {
        do {
            // New Activity List 받아오기
            let response = try await NetworkService.shared.fetchNewActivityList(query: NewActivityQuery(country: state.currentCountry.rawValue, category: state.currentCategory.rawValue))
            
            guard let first = response.data.first,
                  let last = response.data.last else { return }
            
            state.newActivityList = [last.toModel()]
            state.newActivityList.append(contentsOf: response.data.map { $0.toModel() })
            state.newActivityList.append(first.toModel())
        } catch {
            print(error)
        }
    }
    
    // MARK: FetchActivityList
    private func fetchActivityList() async {
        do {
            // ActivityList 받아오기
            let query = ActivityQuery(country: state.currentCountry.rawValue,
                                      category: state.currentCategory.rawValue,
                                      limit: limit,
                                      next: state.next)
            let result = try await NetworkService.shared.fetchActivityList(query: query)
            state.activityList = result.data.map { $0.toActivityModel() }
            nextPostId = result.nextCursor
        } catch {
            print(error)
        }
    }
    
    // MARK: FetchMoreActivityList
    private func fetchMoreActivityList() {
        Task {
            do {
                let query = ActivityQuery(country: state.currentCountry.rawValue,
                                          category: state.currentCategory.rawValue,
                                          limit: limit,
                                          next: state.next)
                let activityList = try await NetworkService.shared.fetchActivityList(query: query)
                state.next = activityList.nextCursor
                state.activityList.append(contentsOf: activityList.data.map { $0.toActivityModel() })
            } catch {
                print(error.localizedDescription)
            }
        }
    }
    
    // MARK: FetchKeep
    private func fetchKeep(item: ActivityModel, idx: Int) {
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
