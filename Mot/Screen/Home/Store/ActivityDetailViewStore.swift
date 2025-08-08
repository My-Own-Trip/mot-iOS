//
//  ActivityDetailViewStore.swift
//  Mot
//
//  Created by 김정윤 on 8/6/25.
//

import Foundation

final class ActivityDetailViewStore: MVIProtocol {
    init(activityId: String) {
        self.state.activityId = activityId
    }
    
    @Published var state = State.init()
    
    struct State {
        var item: ActivityDetailModel = .init(id: "", title: "", desc: "", country: "", thumbnails: [], longitude: 0, latitude: 0, originalPrice: 0, priceFinal: 0, pointReward: 0, totalOrderCnt: 0, minHeight: 0, minAge: 0, maxParticipants: 0, keepCount: 0, isKeep: false, schedule: [], reservationList: [])
        var dateList: [(original: String, formatted: String)] = [] // 예약 가능한 날짜 모음
        var amList: [[ReservationTime]] = [] // 오전 시간대 예약 리스트
        var pmList: [[ReservationTime]] = [] // 오후 시간대 예약 리스트
        var selectedTime = "" // 선택한 시간 = 선택한 날짜 idx + 선택한 시간
        var selectedDateIdx = 0 // 선택한 날짜
        var isEnabledPayment = false // 현재 결제가능한 상태
        var isKeep = false // 킾 상태
        var thumbList: [URL?] = [] // 썸네일 링크 리스트
        var thumbExtList: [Bool] = [] // 비디오라면 true, 아니라면 false
        var isPlaying = false // 영상 재생상태
        var activityId = "" // 액티빅티 아이디
        var selectedThumbIdx = 0 // 선택한 썸네일 인덱스
        
        var merchantId = ""
        var price = 0
        var paymentViewAppear = false
        var sheetAppearToggleCount = 0
        var productName = ""
    }
    
    enum Intent {
        case viewOnAppear
        case selectDate(_ idx: Int)
        case selectTime(_ date: String)
        case keepActivity
        case playVideo
        case tapThumb(_ idx: Int)
        case pay
        case dismissPaymentView
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .viewOnAppear:
            Task {
                do {
                    let result = try await NetworkService.shared.fetchActivityDetail(activityId: state.activityId).toActivityDetailViewModel()
                    state.item = result
                    
                    state.dateList = result.reservationList.map { ($0.itemName, $0.formattedDateString) }
                    state.amList = result.reservationList.map { $0.times.filter { $0.isAM } }
                    state.pmList = result.reservationList.map { $0.times.filter { !$0.isAM } }
                    
                    state.isKeep = result.isKeep
                    
                    state.thumbList = result.thumbnails.map { $0.thumbURL }
                    state.thumbExtList = result.thumbnails.map { $0.isVideo }
                } catch {
                    print(error.localizedDescription)
                }
            }
            
        case .selectDate(let idx):
            state.selectedDateIdx = idx
            state.selectedTime = ""
            state.isEnabledPayment = false
            
        case .selectTime(let date):
            state.selectedTime = "\(state.selectedDateIdx) \(date)"
            state.isEnabledPayment = true
            
        case .keepActivity:
            Task {
                do {
                    let query = KeepQuery(keepStatus: !state.isKeep)
                    let result = try await NetworkService.shared.fetchKeep(query: query, activityId: state.item.id)
                    state.isKeep = result.keepStatus
                } catch {
                    print(error.localizedDescription)
                }
            }
            
        case .playVideo:
            state.isPlaying = true
            
        case .tapThumb(let idx):
            state.selectedThumbIdx = idx
            
        case .pay:
            let id = state.item.id
            let selectedDate = state.dateList[state.selectedDateIdx].original
            let selectedTime = String(state.selectedTime.split(separator: " ")[1])
            let price = state.item.priceFinal
            let participantCount = 1
            let query = PayQuery(activityId: id, reservationItemName: selectedDate, reservationItemTime: selectedTime, participantCount: participantCount, totalPrice: price)
            
            Task {
                do {
                    let result = try await NetworkService.shared.fetchOrder(query: query)
                    state.merchantId = result.orderCode
                    state.price = result.totalPrice
                    state.paymentViewAppear = true
                    state.productName = state.item.title
                    state.sheetAppearToggleCount += 1
                } catch {
                    print(error.localizedDescription)
                }
            }
            
        case .dismissPaymentView:
            state.paymentViewAppear = false
        }
    }
}
