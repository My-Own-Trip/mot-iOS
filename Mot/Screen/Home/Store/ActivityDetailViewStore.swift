//
//  ActivityDetailViewStore.swift
//  Mot
//
//  Created by 김정윤 on 8/6/25.
//

import Foundation

final class ActivityDetailViewStore: MVIProtocol {
    @Published var state = State.init()
    
    struct State {
        var item: ActivityDetailModel = .init(id: "", title: "", desc: "", country: "", thumbnails: [], longitude: 0, latitude: 0, originalPrice: 0, priceFinal: 0, pointReward: 0, totalOrderCnt: 0, minHeight: 0, minAge: 0, maxParticipants: 0, keepCount: 0, isKeep: false, schedule: [], reservationList: [])
        var dateList: [String] = []
        var amList: [[ReservationTime]] = []
        var pmList: [[ReservationTime]] = []
        var selectedTime = ""
        var selectedDateIdx = 0
        var isEnabledPayment = false
        var isKeep = false
    }
    
    enum Intent {
        case viewOnAppear
        case selectDate(_ idx: Int)
        case selectTime(_ date: String)
        case keepActivity
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .viewOnAppear:
            Task {
                do {
                    let result = try await NetworkService.shared.fetchActivityDetail(activityId: "688c9f86eb6219b2745af143").toActivityDetailViewModel()
                    state.item = result
                    state.dateList = result.reservationList.map { $0.formattedDateString }
                    state.amList = result.reservationList.map { $0.times.filter { $0.isAM } }
                    state.pmList = result.reservationList.map { $0.times.filter { !$0.isAM } }
                    state.isKeep = result.isKeep
                } catch {
                    print(error.localizedDescription)
                }
            }
            
        case .selectDate(let idx):
            state.selectedDateIdx = idx
            state.selectedTime = ""
            state.isEnabledPayment = false
            
        case .selectTime(let date):
            state.selectedTime = "\(state.selectedDateIdx)\(date)"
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
        }
    }
}
