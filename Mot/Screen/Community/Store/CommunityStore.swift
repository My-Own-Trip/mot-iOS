//
//  CommunityStore.swift
//  Mot
//
//  Created by 아라 on 8/11/25.
//

import Foundation

final class CommunityStore: MVIProtocol {
    @Published var state: State
    
    private var nextPostId: String = ""
    private var isFetchNext: Bool = false
    private let minValue: CGFloat = 100
    private let maxValue: CGFloat = 5000
    private let step: CGFloat = 100
    
    init() {
        self.state = State(
            locationPostList: [],
            currentLongitude: nil,
            currentLatitude: nil,
            currentSortType: .createdAt,
            currentDistance: nil,
            currentDistanceText: "Max",
            isShowingSortMenu: false,
            isShowingPostDetail: (false, ""),
            dragOffset: 0,
            progressRatio: 1.0
        )
    }
    
    struct State {
        let locationPostList: [LocationPostModel]
        let currentLongitude: Double?
        let currentLatitude: Double?
        let currentSortType: PostSortType
        let currentDistance: Int?
        let currentDistanceText: String
        let isShowingSortMenu: Bool
        let isShowingPostDetail: (isShowing: Bool, id: String)
        let dragOffset: CGFloat
        let progressRatio: CGFloat
    }
    
    enum Intent {
        case onAppear
        case sortMenuBtnTapped
        case selectSortType(PostSortType)
        case changeDistance(Int)
        case postScrapBtnTapped(LocationPostModel)
        case postItemTapped(LocationPostModel)
        case updatePostList
        case searchBtnTapped
        case dragActivity(CGFloat)
        case updateProgressValue(CGFloat)
        case dragProgress(CGFloat)
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .onAppear:
            Task {
                let newList = await fetchLocationPostList()
                state = State(
                    locationPostList: newList,
                    currentLongitude: state.currentLongitude,
                    currentLatitude: state.currentLatitude,
                    currentSortType: state.currentSortType,
                    currentDistance: state.currentDistance,
                    currentDistanceText: state.currentDistanceText,
                    isShowingSortMenu: state.isShowingSortMenu,
                    isShowingPostDetail: state.isShowingPostDetail,
                    dragOffset: state.dragOffset,
                    progressRatio: state.progressRatio
                )
            }
            
        case .sortMenuBtnTapped:
            state = State(
                locationPostList: state.locationPostList,
                currentLongitude: state.currentLongitude,
                currentLatitude: state.currentLatitude,
                currentSortType: state.currentSortType,
                currentDistance: state.currentDistance,
                currentDistanceText: state.currentDistanceText,
                isShowingSortMenu: !state.isShowingSortMenu,
                isShowingPostDetail: state.isShowingPostDetail,
                dragOffset: state.dragOffset,
                progressRatio: state.progressRatio
            )
            
        case .selectSortType(let type):
            Task {
                let newList = await fetchLocationPostList()
                state = State(
                    locationPostList: newList,
                    currentLongitude: state.currentLongitude,
                    currentLatitude: state.currentLatitude,
                    currentSortType: type,
                    currentDistance: state.currentDistance,
                    currentDistanceText: state.currentDistanceText,
                    isShowingSortMenu: false,
                    isShowingPostDetail: state.isShowingPostDetail,
                    dragOffset: state.dragOffset,
                    progressRatio: state.progressRatio
                )
            }
            
        case .changeDistance(let distance):
            state = State(
                locationPostList: state.locationPostList,
                currentLongitude: state.currentLongitude,
                currentLatitude: state.currentLatitude,
                currentSortType: state.currentSortType,
                currentDistance: distance,
                currentDistanceText: state.currentDistanceText,
                isShowingSortMenu: state.isShowingSortMenu,
                isShowingPostDetail: state.isShowingPostDetail,
                dragOffset: state.dragOffset,
                progressRatio: state.progressRatio
            )
            
        case .postScrapBtnTapped(let item):
            updatePostLike(item)
            
        case .postItemTapped(let locationPost):
            state = State(
                locationPostList: state.locationPostList,
                currentLongitude: state.currentLongitude,
                currentLatitude: state.currentLatitude,
                currentSortType: state.currentSortType,
                currentDistance: state.currentDistance,
                currentDistanceText: state.currentDistanceText,
                isShowingSortMenu: state.isShowingSortMenu,
                isShowingPostDetail: (true, locationPost.postId),
                dragOffset: state.dragOffset,
                progressRatio: state.progressRatio
            )
            
        case .updatePostList:
            if nextPostId != "0" {
                Task {
                    isFetchNext = true
                    let newList = await fetchLocationPostList()
                    state = State(
                        locationPostList: state.locationPostList + newList,
                        currentLongitude: state.currentLongitude,
                        currentLatitude: state.currentLatitude,
                        currentSortType: state.currentSortType,
                        currentDistance: state.currentDistance,
                        currentDistanceText: state.currentDistanceText,
                        isShowingSortMenu: state.isShowingSortMenu,
                        isShowingPostDetail: state.isShowingPostDetail,
                        dragOffset: state.dragOffset,
                        progressRatio: state.progressRatio
                    )
                }
            }
        case .searchBtnTapped:
            // TODO: 서치 화면 따로 만들지? 고민
            break
        case .dragActivity(let value):
            state = State(
                locationPostList: state.locationPostList,
                currentLongitude: state.currentLongitude,
                currentLatitude: state.currentLatitude,
                currentSortType: state.currentSortType,
                currentDistance: state.currentDistance,
                currentDistanceText: state.currentDistanceText,
                isShowingSortMenu: state.isShowingSortMenu,
                isShowingPostDetail: state.isShowingPostDetail,
                dragOffset: value,
                progressRatio: state.progressRatio
            )
            
        case .updateProgressValue(let progress):
            Task {
                let newDistance = updateDistance(progress)
                let newDistanceText = updateDistanceText(progress)
                let newList = await fetchLocationPostList()
                
                state = State(
                    locationPostList: newList,
                    currentLongitude: state.currentLongitude,
                    currentLatitude: state.currentLatitude,
                    currentSortType: state.currentSortType,
                    currentDistance: newDistance,
                    currentDistanceText: newDistanceText,
                    isShowingSortMenu: state.isShowingSortMenu,
                    isShowingPostDetail: state.isShowingPostDetail,
                    dragOffset: state.dragOffset,
                    progressRatio: progress
                )
            }
        case .dragProgress(let rawProgress):
            let rawValue = minValue + rawProgress * (maxValue - minValue)
            let steppedValue = (rawValue / step).rounded() * step
            let progress = (steppedValue - minValue) / (maxValue - minValue)
            
            let newDistance = updateDistance(progress)
            let newDistanceText = updateDistanceText(progress)
            
            state = State(
                locationPostList: state.locationPostList,
                currentLongitude: state.currentLongitude,
                currentLatitude: state.currentLatitude,
                currentSortType: state.currentSortType,
                currentDistance: newDistance,
                currentDistanceText: newDistanceText,
                isShowingSortMenu: state.isShowingSortMenu,
                isShowingPostDetail: state.isShowingPostDetail,
                dragOffset: state.dragOffset,
                progressRatio: progress
            )
        }
    }
}

extension CommunityStore {
    private func fetchLocationPostList() async -> [LocationPostModel] {
        do {
            let response = try await NetworkService.shared.fetchLocationPosts(
                query: LocationPostQuery(
                    country: nil,
                    category: nil,
                    longitude: state.currentLongitude,
                    latitude: state.currentLatitude,
                    maxDistance: state.currentDistance,
                    next: isFetchNext ? nextPostId : nil,
                    orderBy: state.currentSortType
                )
            )
            isFetchNext = false
            nextPostId = response.nextCursor
            print(state.locationPostList)
            return response.data.map { $0.toModel() }
        } catch {
            print(error)
            return []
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
                
                var list = state.locationPostList
                list[index].isLike = response.likeStatus
                
                state = State(
                    locationPostList: list,
                    currentLongitude: state.currentLongitude,
                    currentLatitude: state.currentLatitude,
                    currentSortType: state.currentSortType,
                    currentDistance: state.currentDistance,
                    currentDistanceText: state.currentDistanceText,
                    isShowingSortMenu: state.isShowingSortMenu,
                    isShowingPostDetail: state.isShowingPostDetail,
                    dragOffset: state.dragOffset,
                    progressRatio: state.progressRatio
                )
                
            } catch {
                print(error)
            }
        }
    }
    
    private func updateDistance(_ progress: CGFloat) -> Int? {
        let value = minValue + progress * (maxValue - minValue)
        let currentDistance = Int((value / step).rounded() * step)
        return currentDistance == 5000 ? nil : currentDistance
    }
    
    private func updateDistanceText(_ progress: CGFloat) -> String {
        guard let distance = state.currentDistance else {
            return "Max"
        }
        
        let unit = distance > 1000 ? "KM" : "M"
        var distanceText = String(distance)
        
        if distance >= 1000 {
            let kmValue = Double(distance) / 1000.0
            distanceText = String(format: "%.1f", kmValue)
        }
        
        return distanceText + unit
    }
}
