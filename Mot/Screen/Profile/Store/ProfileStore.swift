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
        var orderList: [MyOrderModel] = [] // 뷰에 보여줄 예약내역
        var fixedOrderList: [MyOrderModel] = [] // 서버로부터 받아온 예약 내역
        var searchKeyword = "" // 액티빅티 검색어
        var top3CategoryName: [String] = [] // 많이 예약한 상위 3개 카테고리명
        var totalAmount = "" // 누적 결제금
        var totalPoint = "" // 누적 적립 포인트
        var orderSortType: OrderSortType = .newest // 현재 예약내역 정렬 타입(기본: 예약 최신순)
        var isPresentingReviewView = false // 리뷰 작성뷰 표출 상태
        var selectedActivityForReview: MyOrderedActivityModel = .init(activityID: "", title: "",
                                                                      country: "", category: "",
                                                                      thumbnail: nil, isVideo: false,
                                                                      price: 0, pointReward: 0) // 리뷰 남기기 위한 액티빅티
        var reviewContent: String = "" // 리뷰 내용
        var reviewImageData: Data? = nil // 리뷰 이미지 데이터
        var reviewRate = 0 // 리뷰 별점
        var selectedOrderCode = "" // 선택한 예약의 orderCode
        var selectedReviewId: String? = nil // 선택한 리뷰의 아이디 (상세정보 불러올 리뷰 아이디)
        var isPresentingdeleteReviewAlertView = false // 리뷰 내 삭제 알림 띄움 상태
        var isEditReviewMode = false // 리뷰 편집모드인지
        var reviewDetail: ReviewDetailModel? // 리뷰 상세정보
        var reviewImage: [String] = []
    }
    
    enum Intent {
        case viewOnAppear
        case typing(String)
        case search(String)
        case sortOrder
        case selectActivityForReview(activity: MyOrderedActivityModel, orderCode: String)
        case cancelReview
        case postReview
        case selectedReviewImageData(Data)
        case reviewRate(Int)
        case selectedReview(acitivity: MyOrderedActivityModel, reviewId: String)
        case deleteReviewTapped
        case realDeleteReview
        case reviewViewAppear
        case reviewViewDisappear
        case reviewEditModeOn
        case updateReview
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
                    state.fixedOrderList = state.orderList
                    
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
            
        case .typing(let keyword):
            state.searchKeyword = keyword
            
        case .search(let keyword):
            if keyword.isEmpty {
                state.orderList = state.fixedOrderList
            } else {
                state.orderList = state.fixedOrderList.filter { $0.activity.title.contains(keyword) }
            }
            
        case .sortOrder:
            state.orderSortType = state.orderSortType == .newest ? .oldest : .newest
            state.orderList.reverse()
            
        case .selectActivityForReview(let activity, let orderCode):
            state.selectedActivityForReview = activity
            state.selectedOrderCode = orderCode
            state.isPresentingReviewView = true
            state.isEditReviewMode = true
            
        case .cancelReview:
            state.isPresentingReviewView = false
            
        case .reviewRate(let rate):
            state.reviewRate = rate
            
        case .postReview:
            Task {
                do {
                    try await uploadReviewImage()
                    let reviewQuery = CreateReviewQuery(content: state.reviewContent,
                                                         rating: state.reviewRate,
                                                        reviewImageURLs: state.reviewImage,
                                                         orderCode: state.selectedOrderCode)
                    let _ = try await NetworkService.shared.postReviewContent(activityId: state.selectedActivityForReview.activityID, query: reviewQuery)
                    
                    state.isPresentingReviewView = false
                } catch {
                    print(error)
                }
            }
            
        case .updateReview:
            Task {
                do {
                    try await uploadReviewImage()
                    let query = UpdateReviewQuery(content: state.reviewContent,
                                                  rating: state.reviewRate,
                                                  reviewImageURLs: state.reviewImage)
                    let activityId = state.selectedActivityForReview.activityID
                    guard let reviewId = state.selectedReviewId else { return }
                    
                    let _ = try await NetworkService.shared.putReview(acitivityId: activityId, reviewId: reviewId, query: query)
                    state.isPresentingReviewView = false
                } catch {
                    print(error)
                }
            }
            
        case .selectedReviewImageData(let data):
            state.reviewImageData = data
            
        case .selectedReview(let activity, let reviewId):
            state.selectedReviewId = reviewId
            state.selectedActivityForReview = activity
            state.isPresentingReviewView = true
            
        case .deleteReviewTapped:
            state.isPresentingdeleteReviewAlertView = true
            
        case .realDeleteReview:
            Task {
                do {
                    let activityId = state.selectedActivityForReview.activityID
                    guard let reviewId = state.selectedReviewId else { return }
                    try await NetworkService.shared.deleteReview(activityId: activityId, reviewId: reviewId)
                    state.isPresentingReviewView = false
                } catch {
                    print(error)
                }
            }
            
        case .reviewEditModeOn:
            state.isEditReviewMode = true
            
        case .reviewViewAppear:
            guard let reviewId = state.selectedReviewId else { return }
            Task {
                do {
                    let activityId = state.selectedActivityForReview.activityID
                    let query = ReviewDetailQuery(activityId: activityId, reviewId: reviewId)
                    let result = try await NetworkService.shared.fetchReviewDetail(query: query).toReivewDetailModel()
                    state.reviewDetail = result
                    state.reviewContent = result.content
                    state.reviewRate = result.rating
                } catch {
                    print(error)
                }
            }
            
        case .reviewViewDisappear:
            send(.viewOnAppear)
            state.selectedReviewId = nil
            state.isEditReviewMode = false
            state.reviewDetail = nil
            state.reviewRate = 0
            state.reviewContent = ""
        }
    }
}

extension ProfileStore {
    // MARK: GetCategoryTop3
    private func getCategoryTop3(_ categoryList: [String]) -> [String] {
        var dict: [String: Int] = [:]
        
        for category in categoryList {
            dict[category, default: 0] += 1
        }
        
        let sortedArray = dict.sorted { $0.value > $1.value }
        let result = sortedArray.prefix(3).map(\.key)
        
        return result
    }
    
    // MARK: UploadReviewImage
    private func uploadReviewImage() async throws {
        guard let imageData = state.reviewImageData else { return }
        let query = ReviewImageQuery(userId: state.profile.userId,
                                     activityId: state.selectedActivityForReview.activityID)
        if let reviewImageURLs = try await NetworkService.shared.postReviewImage(query: query, image: imageData) {
            state.reviewImage = reviewImageURLs.reviewImageURLs
        }
    }
}
