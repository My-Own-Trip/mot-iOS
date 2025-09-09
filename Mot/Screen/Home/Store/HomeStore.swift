//
//  HomeStore.swift
//  Mot
//
//  Created by 아라 on 8/4/25.
//

import Foundation
import Combine

final class HomeStore: MVIProtocol {
    @Published var state = State(isLoading: false,
                                 newActivityList: [],
                                 activityList: [],
                                 isOpenCountryList: false,
                                 currentCategory: .none,
                                 currentCountry: .none,
                                 currentActivityIndex: 1,
                                 dragOffset: 0,
                                 isDragging: false)
    
    private var nextPostId: String = ""
    private var isFetchNext: Bool = false
    private let minValue: CGFloat = 100
    private let maxValue: CGFloat = 5000
    private let step: CGFloat = 100
    private let limit = 5
    private var next = ""
    
    struct State {
        let isLoading: Bool
        let newActivityList: [NewActivityModel]
        let activityList: [ActivityModel]
        let isOpenCountryList: Bool
        
        let currentCategory: Category
        let currentCountry: Country
        
        let currentActivityIndex: Int
        let dragOffset: CGFloat
        let isDragging: Bool
        var itemForDetail: NewActivityModel? // view에서 상세뷰를 가져올 때 사용하므로 예외적 var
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
            fetchAllActivityItems(.initialView, category: state.currentCategory, country: state.currentCountry)
            
        case .countryToggleBtnTapped:
            let isOpened = state.isOpenCountryList
            state = State(isLoading: state.isLoading,
                          newActivityList: state.newActivityList,
                          activityList: state.activityList,
                          isOpenCountryList: !isOpened,
                          currentCategory: state.currentCategory,
                          currentCountry: state.currentCountry,
                          currentActivityIndex: state.currentActivityIndex,
                          dragOffset: state.dragOffset,
                          isDragging: state.isDragging,
                          itemForDetail: nil)
            
        case .selectedCountry(let country):
            let selectedCountry = country == state.currentCountry ? .none : country
            fetchAllActivityItems(.filter, category: state.currentCategory, country: selectedCountry)
            
        case .selectedCategory(let category):
            let selectedCategory = state.currentCategory == category ? .none : category
            fetchAllActivityItems(.filter, category: selectedCategory, country: state.currentCountry)
            
        case .dragActivity(let value):
            state = State(isLoading: state.isLoading,
                          newActivityList: state.newActivityList,
                          activityList: state.activityList,
                          isOpenCountryList: state.isOpenCountryList,
                          currentCategory: state.currentCategory,
                          currentCountry: state.currentCountry,
                          currentActivityIndex: state.currentActivityIndex,
                          dragOffset: value,
                          isDragging: state.isDragging,
                          itemForDetail: nil)
            
        case .updateActivityIndex(let index):
            state = State(isLoading: state.isLoading,
                          newActivityList: state.newActivityList,
                          activityList: state.activityList,
                          isOpenCountryList: state.isOpenCountryList,
                          currentCategory: state.currentCategory,
                          currentCountry: state.currentCountry,
                          currentActivityIndex: index,
                          dragOffset: state.dragOffset,
                          isDragging: state.isDragging,
                          itemForDetail: nil)
            
        case .keep(let item, let idx):
            fetchKeep(item: item, idx: idx)
            
        case .loadMoreActivites:
            guard next != "0" else { return }
            fetchMoreActivityList()
            
        case .startDrag:
            state = State(isLoading: state.isLoading,
                          newActivityList: state.newActivityList,
                          activityList: state.activityList,
                          isOpenCountryList: state.isOpenCountryList,
                          currentCategory: state.currentCategory,
                          currentCountry: state.currentCountry,
                          currentActivityIndex: state.currentActivityIndex,
                          dragOffset: state.dragOffset,
                          isDragging: true,
                          itemForDetail: nil)
            
        case .stopDrag:
            state = State(isLoading: state.isLoading,
                          newActivityList: state.newActivityList,
                          activityList: state.activityList,
                          isOpenCountryList: state.isOpenCountryList,
                          currentCategory: state.currentCategory,
                          currentCountry: state.currentCountry,
                          currentActivityIndex: state.currentActivityIndex,
                          dragOffset: state.dragOffset,
                          isDragging: false,
                          itemForDetail: nil)
            
        case .tappedNewActivityView(let item):
            state = State(isLoading: state.isLoading,
                          newActivityList: state.newActivityList,
                          activityList: state.activityList,
                          isOpenCountryList: state.isOpenCountryList,
                          currentCategory: state.currentCategory,
                          currentCountry: state.currentCountry,
                          currentActivityIndex: state.currentActivityIndex,
                          dragOffset: state.dragOffset,
                          isDragging: state.isDragging,
                          itemForDetail: item)
        }
    }
}

extension HomeStore {
    // MARK: FetchAllActivityItems
    private func fetchAllActivityItems(_ fetchCase: FetchCase, category: Category, country: Country) {
        Task {
            if fetchCase == .initialView { // 첫뷰 로드시 로딩뷰 보이게
                // 로딩 시작
                state = State(isLoading: true,
                              newActivityList: state.newActivityList,
                              activityList: state.activityList,
                              isOpenCountryList: state.isOpenCountryList,
                              currentCategory: category,
                              currentCountry: country,
                              currentActivityIndex: state.currentActivityIndex,
                              dragOffset: state.dragOffset,
                              isDragging: state.isDragging,
                              itemForDetail: nil)
                
                let newActivityList = await fetchNewActvitiyList(category: category, country: country)
                let activityList = await fetchActivityList(category: category, country: country)
                
                // 로딩 끝
                state = State(isLoading: false,
                              newActivityList: newActivityList,
                              activityList: activityList,
                              isOpenCountryList: state.isOpenCountryList,
                              currentCategory: category,
                              currentCountry: country,
                              currentActivityIndex: state.currentActivityIndex,
                              dragOffset: state.dragOffset,
                              isDragging: state.isDragging,
                              itemForDetail: nil)
            } else { // 필터링했을 때 로딩뷰 안 보이게
                let newActivityList = await fetchNewActvitiyList(category: category, country: country)
                let activityList = await fetchActivityList(category: category, country: country)
                state = State(isLoading: state.isLoading,
                              newActivityList: newActivityList,
                              activityList: activityList,
                              isOpenCountryList: state.isOpenCountryList,
                              currentCategory: category,
                              currentCountry: country,
                              currentActivityIndex: state.currentActivityIndex,
                              dragOffset: state.dragOffset,
                              isDragging: state.isDragging,
                              itemForDetail: nil)
                
            }
        }
    }
    
    // MARK: FetchNewActivityList
    private func fetchNewActvitiyList(category: Category, country: Country) async -> [NewActivityModel] {
        do {
            // New Activity List 받아오기
            let query = NewActivityQuery(country: country.rawValue, category: category.rawValue)
            let response = try await NetworkService.shared.fetchNewActivityList(query: query)
            
            guard let first = response.data.first,
                  let last = response.data.last else { return [] }
            
            var list = [last.toModel()]
            list.append(contentsOf: response.data.map { $0.toModel() })
            list.append(first.toModel())
            
            return list
        } catch {
            print(error)
            return []
        }
    }
    
    // MARK: FetchActivityList
    private func fetchActivityList(category: Category, country: Country) async -> [ActivityModel] {
        do {
            // ActivityList 받아오기
            let query = ActivityQuery(country: country.rawValue,
                                      category: category.rawValue,
                                      limit: limit,
                                      next: next)
            let result = try await NetworkService.shared.fetchActivityList(query: query)
            let list = result.data.map { $0.toActivityModel() }

            nextPostId = result.nextCursor
            return list
        } catch {
            print(error)
            return []
        }
    }
    
    // MARK: FetchMoreActivityList
    private func fetchMoreActivityList() {
        Task {
            do {
                let query = ActivityQuery(country: state.currentCountry.rawValue,
                                          category: state.currentCategory.rawValue,
                                          limit: limit,
                                          next: next)
                let activityList = try await NetworkService.shared.fetchActivityList(query: query)
                next = activityList.nextCursor
                var list = state.activityList
                list.append(contentsOf: activityList.data.map { $0.toActivityModel() })
                
                state = State(isLoading: state.isLoading,
                              newActivityList: state.newActivityList,
                              activityList: list,
                              isOpenCountryList: state.isOpenCountryList,
                              currentCategory: state.currentCategory,
                              currentCountry: state.currentCountry,
                              currentActivityIndex: state.currentActivityIndex,
                              dragOffset: state.dragOffset,
                              isDragging: state.isDragging,
                              itemForDetail: nil)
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
                
                var list = state.activityList
                list[idx].isKeep = result.keepStatus
                
                state = State(isLoading: state.isLoading,
                              newActivityList: state.newActivityList,
                              activityList: list,
                              isOpenCountryList: state.isOpenCountryList,
                              currentCategory: state.currentCategory,
                              currentCountry: state.currentCountry,
                              currentActivityIndex: state.currentActivityIndex,
                              dragOffset: state.dragOffset,
                              isDragging: state.isDragging,
                              itemForDetail: nil)
            } catch {
                print(error.localizedDescription)
            }
        }
    }
}
