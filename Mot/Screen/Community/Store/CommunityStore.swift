//
//  CommunityStore.swift
//  Mot
//
//  Created by 아라 on 8/11/25.
//

import Foundation

final class CommunityStore: MVIProtocol {
    @Published var state = State()
    
    private var nextPostId: String = ""
    private var isFetchNext: Bool = false
    private let minValue: CGFloat = 100
    private let maxValue: CGFloat = 5000
    private let step: CGFloat = 100
    
    struct State {
        var locationPostList: [LocationPostModel] = []
        var currentLongitude: Double?
        var currentLatitude: Double?
        var currentSortType: PostSortType = .createdAt
        var currentDistance: Int?
        var currentDistanceText = "Max"
        var isShowingSortMenu = false
        var isShowingPostDetail: (isShowing: Bool, id: String) = (false, "")
        var dragOffset: CGFloat = 0
        var progressRatio: CGFloat = 1.0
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
            fetchLocationPostList()
        case .sortMenuBtnTapped:
            state.isShowingSortMenu.toggle()
        case .selectSortType(let type):
            state.locationPostList = []
            state.currentSortType = type
            state.isShowingSortMenu = false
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

extension CommunityStore {
    private func fetchLocationPostList() {
        Task {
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
                state.locationPostList.append(contentsOf: response.data.map { $0.toModel() })
                isFetchNext = false
                nextPostId = response.nextCursor
                print(state.locationPostList)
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
