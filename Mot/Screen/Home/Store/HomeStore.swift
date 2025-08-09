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
    private var maxDistance: Double?
    private var isFetchNext: Bool = false
    
    struct State {
        var newActivityList: [NewActivityModel] = []
        var locationPostList: [LocationPost] = []
        var isOpenCountryList = false
        var currentCategory: Category = .none
        var currentCountry: Country = .none
        var currentLongitude: Double?
        var currentLatitude: Double?
        var currentSortType: PostSortType = .createdAt
        var isShowingAllActivityView: (isShowing: Bool, category: Category, country: Country) = (false, .none, .none)
        var isShowingActivityDetailView: (isShowing: Bool, id: String) = (false, "")
        var isShowingPostDetail: (isShowing: Bool, id: String) = (false, "")
        var currentActivityIndex: Int = 1
        var dragOffset: CGFloat = 0
    }
    
    enum Intent {
        case onAppear
        case countryToggleBtnTapped
        case selectedCountry(Country)
        case selectedCategory(Category)
        case allActivityBtnTapped
        case activityItemTapped(NewActivity)
        case postSortBtnTapped(PostSortType)
        case changeDistance(Double)
        case postItemTapped(LocationPost)
        case updatePostList
        case searchBtnTapped
        case dragActivity(CGFloat)
        case updateActivityIndex(Int)
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .onAppear:
            fetchNewActivityList()
            fetchLocationPostList()
        case .countryToggleBtnTapped:
            state.isOpenCountryList.toggle()
        case .selectedCountry(let country):
            state.currentCountry = country
            fetchNewActivityList()
            fetchLocationPostList()
        case .selectedCategory(let category):
            state.currentCategory = category
            fetchNewActivityList()
            fetchLocationPostList()
        case .allActivityBtnTapped:
            state.isShowingAllActivityView = (true, state.currentCategory, state.currentCountry)
        case .activityItemTapped(let newActivity):
            state.isShowingActivityDetailView = (true, newActivity.activityID)
        case .postSortBtnTapped(let postSortType):
            state.currentSortType = postSortType
            fetchLocationPostList()
        case .changeDistance(let double):
            maxDistance = double
        case .postItemTapped(let locationPost):
            state.isShowingPostDetail = (true, locationPost.postID)
        case .updatePostList:
            isFetchNext = true
        case .searchBtnTapped:
            // TODO: 서치 화면 따로 만들지? 고민
            break
        case .dragActivity(let value):
            state.dragOffset = value
        case .updateActivityIndex(let index):
            state.currentActivityIndex = index
        }
    }
}

extension HomeStore {
    private func fetchNewActivityList() {
        Task {
            do {
                let response = try await NetworkService.shared.fetchNewActivityList(country: state.currentCountry.rawValue, category: state.currentCategory.rawValue)
                
                guard let first = response.data.first,
                      let last = response.data.last else { return }
                print(response.data)
                state.newActivityList = [last.toModel()]
                state.newActivityList.append(contentsOf: response.data.map { $0.toModel() })
                state.newActivityList.append(first.toModel())
            } catch {
                print(error)
            }
        }
    }
    
    private func fetchLocationPostList() {
        Task {
            do {
                let response = try await NetworkService.shared.fetchLocationPosts(
                    query: LocationPostQuery(
                        country: state.currentCountry.rawValue,
                        category: state.currentCategory.rawValue,
                        longitude: state.currentLongitude,
                        latitude: state.currentLatitude,
                        maxDistance: maxDistance,
                        next: isFetchNext ? nextPostId : nil,
                        orderBy: state.currentSortType
                    )
                )
                state.locationPostList = response.data
                isFetchNext = false
            } catch {
                print(error)
            }
        }
    }
}
