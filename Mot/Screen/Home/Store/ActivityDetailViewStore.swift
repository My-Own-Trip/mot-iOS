//
//  ActivityDetailViewStore.swift
//  Mot
//
//  Created by 김정윤 on 8/6/25.
//

import Foundation

final class ActivityDetailViewStore: MVIProtocol {
    @Published var state = State(
        item: .init(
            id: "",
            title: "",
            desc: "",
            country: "",
            thumbnails: [],
            longitude: 0,
            latitude: 0,
            originalPrice: 0,
            priceFinal: 0,
            pointReward: 0,
            totalOrderCnt: 0,
            minHeight: 0,
            minAge: 0,
            maxParticipants: 0,
            keepCount: 0,
            isKeep: false,
            schedule: [],
            reservationList: [],
            creator: ActivityCreatorModel(
                userId: "",
                nick: "알수없음",
                introduction: "",
                profileImage: nil
            )
        ),
        dateList: [], // 예약 가능한 날짜 모음
        amList: [], // 오전 시간대 예약 리스트
        pmList: [], // 오후 시간대 예약 리스트
        selectedTime: "", // 선택한 시간 = 선택한 날짜 idx + 선택한 시간
        selectedDateIdx: 0, // 선택한 날짜
        isEnabledPayment: false, // 현재 결제가능한 상태
        isKeep: false, // 킾 상태
        thumbList: [], // 썸네일 링크 리스트
        thumbExtList: [], // 비디오라면 true, 아니라면 false
        isPlaying: false, // 영상 재생상태
        activityId: "", // 액티빅티 아이디
        selectedThumbIdx: 0, // 선택한 썸네일 인덱스
        paymentItem: PaymentItem(merchantId: "", ProductName: "", amount: 0), // 결제할 때 사용하는 데이터
        paymentViewAppear: false, // 결제뷰 보이게 안 보이게
        impUID: "", // 결제 후 받아오는 코드
        rating: "" // 별점
    )
    
    init(activityId: String) {
        state = State(
            item: state.item,
            dateList: state.dateList,
            amList: state.amList,
            pmList: state.pmList,
            selectedTime: state.selectedTime,
            selectedDateIdx: state.selectedDateIdx,
            isEnabledPayment: state.isEnabledPayment,
            isKeep: state.isKeep,
            thumbList: state.thumbList,
            thumbExtList: state.thumbExtList,
            isPlaying: state.isPlaying,
            activityId: activityId, // 액티빅티 아이디 주입
            selectedThumbIdx: state.selectedThumbIdx,
            paymentItem: state.paymentItem,
            paymentViewAppear: state.paymentViewAppear,
            impUID: state.impUID,
            rating: state.rating
        )
    }
    
    struct State {
        let item: ActivityDetailModel
        let dateList: [(original: String, formatted: String)] // 예약 가능한 날짜 모음
        let amList: [[ReservationTime]] // 오전 시간대 예약 리스트
        let pmList: [[ReservationTime]] // 오후 시간대 예약 리스트
        let selectedTime: String // 선택한 시간 = 선택한 날짜 idx + 선택한 시간
        let selectedDateIdx: Int // 선택한 날짜
        let isEnabledPayment: Bool // 현재 결제가능한 상태
        let isKeep: Bool // 킾 상태
        let thumbList: [URL?] // 썸네일 링크 리스트
        let thumbExtList: [Bool] // 비디오라면 true, 아니라면 false
        let isPlaying: Bool // 영상 재생상태
        let activityId: String // 액티빅티 아이디
        let selectedThumbIdx: Int // 선택한 썸네일 인덱스
        let paymentItem: PaymentItem // 결제할 때 사용하는 데이터
        var paymentViewAppear: Bool // 결제뷰 보이게 안 보이게
        let impUID: String // 결제 후 받아오는 코드
        let rating: String // 별점
    }
    
    enum Intent {
        case viewOnAppear
        case selectDate(_ idx: Int)
        case selectTime(_ date: String)
        case keepActivity
        case playVideo
        case playOrPause
        case tapThumb(_ idx: Int)
        case pay
        case chat
        case validateOrder(impUID: String?, errorMessage: String?)
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .viewOnAppear:
            Task {
                do {
                    // 액티비티 상세 정보 조회
                    let result = try await NetworkService.shared
                        .fetchActivityDetail(activityId: state.activityId)
                        .toActivityDetailViewModel()
                    
                    // 상태 업데이트
                    state = State(
                        item: result,
                        dateList: result.reservationList.map { ($0.itemName, $0.formattedDateString) },
                        amList: result.reservationList.map { $0.times.filter { $0.isAM } },
                        pmList: result.reservationList.map { $0.times.filter { !$0.isAM } },
                        selectedTime: state.selectedTime,
                        selectedDateIdx: state.selectedDateIdx,
                        isEnabledPayment: state.isEnabledPayment,
                        isKeep: result.isKeep,
                        thumbList: result.thumbnails.map { $0.thumbURL },
                        thumbExtList: result.thumbnails.map { $0.isVideo },
                        isPlaying: state.isPlaying,
                        activityId: state.activityId,
                        selectedThumbIdx: state.selectedThumbIdx,
                        paymentItem: state.paymentItem,
                        paymentViewAppear: state.paymentViewAppear,
                        impUID: state.impUID,
                        rating: state.rating
                    )
                    
                    // 별점 정보 가져오기
                    let rateResult = try await NetworkService.shared
                        .fetchReviewRate(activityId: state.activityId)
                    
                    var updatedItem = state.item
                    updatedItem.reviewRate = rateResult.rateString
                    
                    state = State(
                        item: updatedItem,
                        dateList: state.dateList,
                        amList: state.amList,
                        pmList: state.pmList,
                        selectedTime: state.selectedTime,
                        selectedDateIdx: state.selectedDateIdx,
                        isEnabledPayment: state.isEnabledPayment,
                        isKeep: state.isKeep,
                        thumbList: state.thumbList,
                        thumbExtList: state.thumbExtList,
                        isPlaying: state.isPlaying,
                        activityId: state.activityId,
                        selectedThumbIdx: state.selectedThumbIdx,
                        paymentItem: state.paymentItem,
                        paymentViewAppear: state.paymentViewAppear,
                        impUID: state.impUID,
                        rating: state.rating
                    )
                } catch {
                    print(error.localizedDescription)
                }
            }
            
        case .selectDate(let idx):
            state = State(
                item: state.item,
                dateList: state.dateList,
                amList: state.amList,
                pmList: state.pmList,
                selectedTime: "",
                selectedDateIdx: idx,
                isEnabledPayment: false,
                isKeep: state.isKeep,
                thumbList: state.thumbList,
                thumbExtList: state.thumbExtList,
                isPlaying: state.isPlaying,
                activityId: state.activityId,
                selectedThumbIdx: state.selectedThumbIdx,
                paymentItem: state.paymentItem,
                paymentViewAppear: state.paymentViewAppear,
                impUID: state.impUID,
                rating: state.rating
            )
            
        case .selectTime(let date):
            state = State(
                item: state.item,
                dateList: state.dateList,
                amList: state.amList,
                pmList: state.pmList,
                selectedTime: "\(state.selectedDateIdx) \(date)",
                selectedDateIdx: state.selectedDateIdx,
                isEnabledPayment: true,
                isKeep: state.isKeep,
                thumbList: state.thumbList,
                thumbExtList: state.thumbExtList,
                isPlaying: state.isPlaying,
                activityId: state.activityId,
                selectedThumbIdx: state.selectedThumbIdx,
                paymentItem: state.paymentItem,
                paymentViewAppear: state.paymentViewAppear,
                impUID: state.impUID,
                rating: state.rating
            )
            
        case .keepActivity:
            Task {
                do {
                    let query = KeepQuery(keepStatus: !state.isKeep)
                    let result = try await NetworkService.shared.fetchKeep(
                        query: query,
                        activityId: state.item.id
                    )
                    state = State(
                        item: state.item,
                        dateList: state.dateList,
                        amList: state.amList,
                        pmList: state.pmList,
                        selectedTime: state.selectedTime,
                        selectedDateIdx: state.selectedDateIdx,
                        isEnabledPayment: state.isEnabledPayment,
                        isKeep: result.keepStatus,
                        thumbList: state.thumbList,
                        thumbExtList: state.thumbExtList,
                        isPlaying: state.isPlaying,
                        activityId: state.activityId,
                        selectedThumbIdx: state.selectedThumbIdx,
                        paymentItem: state.paymentItem,
                        paymentViewAppear: state.paymentViewAppear,
                        impUID: state.impUID,
                        rating: state.rating
                    )
                } catch {
                    print(error.localizedDescription)
                }
            }
            
        case .playVideo:
            state = State(
                item: state.item,
                dateList: state.dateList,
                amList: state.amList,
                pmList: state.pmList,
                selectedTime: state.selectedTime,
                selectedDateIdx: state.selectedDateIdx,
                isEnabledPayment: state.isEnabledPayment,
                isKeep: state.isKeep,
                thumbList: state.thumbList,
                thumbExtList: state.thumbExtList,
                isPlaying: true,
                activityId: state.activityId,
                selectedThumbIdx: state.selectedThumbIdx,
                paymentItem: state.paymentItem,
                paymentViewAppear: state.paymentViewAppear,
                impUID: state.impUID,
                rating: state.rating
            )
            
        case .playOrPause:
            state = State(
                item: state.item,
                dateList: state.dateList,
                amList: state.amList,
                pmList: state.pmList,
                selectedTime: state.selectedTime,
                selectedDateIdx: state.selectedDateIdx,
                isEnabledPayment: state.isEnabledPayment,
                isKeep: state.isKeep,
                thumbList: state.thumbList,
                thumbExtList: state.thumbExtList,
                isPlaying: !state.isPlaying,
                activityId: state.activityId,
                selectedThumbIdx: state.selectedThumbIdx,
                paymentItem: state.paymentItem,
                paymentViewAppear: state.paymentViewAppear,
                impUID: state.impUID,
                rating: state.rating
            )
            
        case .tapThumb(let idx):
            state = State(
                item: state.item,
                dateList: state.dateList,
                amList: state.amList,
                pmList: state.pmList,
                selectedTime: state.selectedTime,
                selectedDateIdx: state.selectedDateIdx,
                isEnabledPayment: state.isEnabledPayment,
                isKeep: state.isKeep,
                thumbList: state.thumbList,
                thumbExtList: state.thumbExtList,
                isPlaying: state.isPlaying,
                activityId: state.activityId,
                selectedThumbIdx: idx,
                paymentItem: state.paymentItem,
                paymentViewAppear: state.paymentViewAppear,
                impUID: state.impUID,
                rating: state.rating
            )
            
        case .chat:
            Task {
                let response = try await NetworkService.shared
                    .fetchChatRoom(state.item.creator.userId)
                
                AppCoordinator.shared.navigateToChatRoom(
                    roomId: response.roomID,
                    nick: state.item.creator.nick
                )
            }
            
        case .pay:
            let id = state.item.id
            let selectedDate = state.dateList[state.selectedDateIdx].original
            let selectedTime = String(state.selectedTime.split(separator: " ")[1])
            let price = state.item.priceFinal
            let participantCount = 1
            
            let query = PayQuery(
                activityId: id,
                reservationItemName: selectedDate,
                reservationItemTime: selectedTime,
                participantCount: participantCount,
                totalPrice: price
            )
            
            Task {
                do {
                    let result = try await NetworkService.shared.fetchOrder(query: query)
                    let merchantId = result.orderCode
                    let productName = state.item.title
                    let amount = result.totalPrice
                    
                    state = State(
                        item: state.item,
                        dateList: state.dateList,
                        amList: state.amList,
                        pmList: state.pmList,
                        selectedTime: state.selectedTime,
                        selectedDateIdx: state.selectedDateIdx,
                        isEnabledPayment: state.isEnabledPayment,
                        isKeep: state.isKeep,
                        thumbList: state.thumbList,
                        thumbExtList: state.thumbExtList,
                        isPlaying: state.isPlaying,
                        activityId: state.activityId,
                        selectedThumbIdx: state.selectedThumbIdx,
                        paymentItem: PaymentItem(
                            merchantId: merchantId,
                            ProductName: productName,
                            amount: amount
                        ),
                        paymentViewAppear: true,
                        impUID: state.impUID,
                        rating: state.rating
                    )
                } catch {
                    print(error.localizedDescription)
                }
            }
            
        case .validateOrder(let impUID, let errorMessage):
            guard let impUID else {
                guard let errorMessage else { return }
                print(errorMessage)
                return
            }
            
            Task {
                do {
                    let query = ValidatePaymentQuery(impUID: impUID)
                    _ = try await NetworkService.shared.validateOrder(query: query)
                    
                    state = State(
                        item: state.item,
                        dateList: state.dateList,
                        amList: state.amList,
                        pmList: state.pmList,
                        selectedTime: state.selectedTime,
                        selectedDateIdx: state.selectedDateIdx,
                        isEnabledPayment: state.isEnabledPayment,
                        isKeep: state.isKeep,
                        thumbList: state.thumbList,
                        thumbExtList: state.thumbExtList,
                        isPlaying: state.isPlaying,
                        activityId: state.activityId,
                        selectedThumbIdx: state.selectedThumbIdx,
                        paymentItem: state.paymentItem,
                        paymentViewAppear: false,
                        impUID: state.impUID,
                        rating: state.rating
                    )
                } catch {
                    print(error.localizedDescription)
                }
            }
        }
    }
}
