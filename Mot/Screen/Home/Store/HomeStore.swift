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
    
    struct State {
        var newActivityList: [NewActivityModel] = []
        var locationPostList: [LocationPostModel] = []
        var isOpenCountryList = false
        var currentCategory: Category = .none
        var currentCountry: Country = .none
        var currentLongitude: Double?
        var currentLatitude: Double?
        var currentSortType: PostSortType = .createdAt
        var currentDistance: Int?
        var currentDistanceText = "Max"
        var isShowingAllActivityView: (isShowing: Bool, category: Category, country: Country) = (false, .none, .none)
        var isShowingActivityDetailView: (isShowing: Bool, id: String) = (false, "")
        var isShowingPostDetail: (isShowing: Bool, id: String) = (false, "")
        var currentActivityIndex: Int = 1
        var dragOffset: CGFloat = 0
        var progressRatio: CGFloat = 1.0
    }
    
    enum Intent {
        case onAppear
        case countryToggleBtnTapped
        case selectedCountry(Country)
        case selectedCategory(Category)
        case allActivityBtnTapped
        case activityItemTapped(NewActivity)
        case postSortBtnTapped
        case changeDistance(Int)
        case postScrapBtnTapped(LocationPostModel)
        case postItemTapped(LocationPostModel)
        case updatePostList
        case searchBtnTapped
        case dragActivity(CGFloat)
        case updateActivityIndex(Int)
        case updateProgressValue(CGFloat)
        case dragProgress(CGFloat)
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .onAppear:
            fetchNewActivityList()
            fetchLocationPostList()
        case .countryToggleBtnTapped:
            state.isOpenCountryList.toggle()
        case .selectedCountry(let country):
            state.locationPostList.removeAll()
            
            state.currentCountry = country
            fetchNewActivityList()
            fetchLocationPostList()
        case .selectedCategory(let category):
            state.locationPostList.removeAll()
            
            state.currentCategory = state.currentCategory == category ? .none : category
            fetchNewActivityList()
            fetchLocationPostList()
        case .allActivityBtnTapped:
            state.isShowingAllActivityView = (true, state.currentCategory, state.currentCountry)
        case .activityItemTapped(let newActivity):
            state.isShowingActivityDetailView = (true, newActivity.activityID)
        case .postSortBtnTapped:
            switch state.currentSortType {
            case .createdAt:
                state.currentSortType = .likes
            case .likes:
                state.currentSortType = .createdAt
            }
            fetchLocationPostList()
        case .changeDistance(let distance):
            state.currentDistance = distance
        case .postScrapBtnTapped(let item):
            updatePostLike(item)
        case .postItemTapped(let locationPost):
            state.isShowingPostDetail = (true, locationPost.postId)
        case .updatePostList:
            if nextPostId != "0" {
                isFetchNext = true
                fetchLocationPostList()
            }
        case .searchBtnTapped:
            // TODO: 서치 화면 따로 만들지? 고민
            break
        case .dragActivity(let value):
            state.dragOffset = value
        case .updateActivityIndex(let index):
            state.currentActivityIndex = index
        case .updateProgressValue(let progress):
            state.locationPostList.removeAll()
            
            state.progressRatio = progress
            updateDistance(progress)
            updateDistanceText(progress)
            fetchLocationPostList()
        case .dragProgress(let rawProgress):
            let rawValue = minValue + rawProgress * (maxValue - minValue)
            let steppedValue = (rawValue / step).rounded() * step
            let progress = (steppedValue - minValue) / (maxValue - minValue)
            
            state.progressRatio = progress
            updateDistance(progress)
            updateDistanceText(progress)
        }
    }
}

extension HomeStore {
    private func fetchNewActivityList() {
        Task {
            do {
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
                        maxDistance: state.currentDistance,
                        next: isFetchNext ? nextPostId : nil,
                        orderBy: state.currentSortType
                    )
                )
                state.locationPostList.append(contentsOf: response.data.map { $0.toModel() })
                isFetchNext = false
                nextPostId = response.nextCursor
            } catch {
                print(error)
            }
        }
    }
    
    private func updatePostLike(_ item: LocationPostModel) {
        var current = item.isLike
        current.toggle()
        
        Task {
            do {
                let response = try await NetworkService.shared.updatePostLike(
                    id: item.postId,
                    request: UpdatePostLikeRequest(
                        likeStatus: current
                    )
                )
                
                guard let index = state.locationPostList.firstIndex(where: { $0.postId == item.postId }) else {
                    return
                }
                
                state.locationPostList[index].isLike = response.likeStatus
            } catch {
                print(error)
            }
        }
    }
    
    private func updateDistance(_ progress: CGFloat) {
        let value = minValue + progress * (maxValue - minValue)
        let currentDistance = Int((value / step).rounded() * step)
        state.currentDistance = currentDistance == 5000 ? nil : currentDistance
    }
    
    private func updateDistanceText(_ progress: CGFloat) {
        guard let distance = state.currentDistance else {
            state.currentDistanceText = "Max"
            return
        }
        
        let unit = distance > 1000 ? "KM" : "M"
        var distanceText = String(distance)
        
        if distance >= 1000 {
            let kmValue = Double(distance) / 1000.0
            distanceText = String(format: "%.1f", kmValue)
        }
        
        state.currentDistanceText = distanceText + unit
    }
}
