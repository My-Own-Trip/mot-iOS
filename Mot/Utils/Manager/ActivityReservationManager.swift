//
//  ActivityReservationManager.swift
//  Mot
//
//  Created by 김정윤 on 11/21/25.
//

import Foundation
import ActivityKit

import Foundation
import ActivityKit

@available(iOS 16.2, *)
class ActivityReservationManager {
    static let shared = ActivityReservationManager()
    private var currentActivity: Activity<ActivityReservationAttributes>?
    private var updateTask: Task<Void, Never>?
    private init() {}

    // MARK: 액티비티 시작
    func startActivity(for order: MyOrderDB, testEndTime: Date? = nil) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            print("Live Activities are not enabled")
            return
        }
        
        // 이미 실행 중인 Activity가 있으면 시작하지 않음
        if currentActivity != nil {
            print("Live Activity already running")
            return
        }
        
        let attributes = ActivityReservationAttributes(
            activityTitle: order.acitivityTitle,
            reservationTime: order.reservationDateString,
            thumbnailData: order.activityThumb,
            participantCount: order.participantCount
        )
        
        let now = Date()
        
        // 테스트 모드면 testEndTime 사용, 아니면 실제 예약 시간 기준으로 계산
        let endTime: Date
        let reservedDate: Date
        
        if let testEndTime = testEndTime {
            endTime = testEndTime
            reservedDate = now // 테스트 모드에서는 지금이 예약 시간
        } else {
            guard let date = order.reservedDate else {
                print("Invalid reservation date")
                return
            }
            reservedDate = date
            endTime = reservedDate.addingTimeInterval(10800) // 예약 시간 + 3시간
        }
        
        let remainingTime = endTime.timeIntervalSince(now)
        
        // 이미 종료 시간이 지났으면 시작하지 않음
        guard remainingTime > 0 else {
            print("Activity time has already passed")
            return
        }
        
        // 상태 결정
        let status: ReservationStatus
        if now < reservedDate {
            status = .upcoming
        } else if remainingTime > 1800 { // 30분 이상 남음
            status = .inProgress
        } else {
            status = .ending
        }
        
        let initialState = ActivityReservationAttributes.ContentState(
            status: status,
            remainingTime: max(0, remainingTime),
            currentTime: now
        )
        
        let activityContent = ActivityContent(
            state: initialState,
            staleDate: nil
        )
        
        do {
            currentActivity = try Activity<ActivityReservationAttributes>.request(
                attributes: attributes,
                content: activityContent,
                pushType: nil
            )
            
            startUpdating(endTime: endTime, reservedDate: reservedDate)
            print("✅ Live Activity started for order: \(order.orderIdD)")
        } catch {
            print("❌ Error starting Live Activity: \(error)")
        }
    }
    
    // MARK: Live Activity 수동 종료
    func endActivity() async {
        guard currentActivity != nil else {
            print("No active Live Activity to end")
            return
        }
        
        let finalState = ActivityReservationAttributes.ContentState(
            status: .completed,
            remainingTime: 0,
            currentTime: Date()
        )
        
        let finalContent = ActivityContent(
            state: finalState,
            staleDate: nil
        )
        
        await currentActivity?.end(
            finalContent,
            dismissalPolicy: .after(.now + 5)
        )
        
        updateTask?.cancel()
        currentActivity = nil
        print("Live Activity ended")
    }

    // MARK: StartUpdating
    private func startUpdating(endTime: Date, reservedDate: Date) {
        updateTask?.cancel() // 기존에 하던 작업 취소
        
        updateTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_000_000_000) // 1초
                
                let now = Date()
                let remainingTime = endTime.timeIntervalSince(now) // 현재 시간이랑 끝나는 시간 간격 계산
                
                // 시간 종료
                if remainingTime <= 0 {
                    await endActivity()
                    break
                }
                
                // 상태 업데이트
                let status: ReservationStatus
                if now < reservedDate {
                    status = .upcoming
                } else if remainingTime > 1800 { // 30분 이상
                    status = .inProgress
                } else {
                    status = .ending
                }
                
                let newState = ActivityReservationAttributes.ContentState(
                    status: status,
                    remainingTime: remainingTime,
                    currentTime: now
                )
                
                let updatedContent = ActivityContent(
                    state: newState,
                    staleDate: nil
                )
                
                // 계산된 상태와 남은 시간 Live Activity에 전달
                await currentActivity?.update(updatedContent)
            }
        }
    }
}
