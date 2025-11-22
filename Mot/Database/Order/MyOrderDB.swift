//
//  MyOrderDB.swift
//  Mot
//
//  Created by 김정윤 on 11/21/25.
//

import Foundation
import RealmSwift

final class MyOrderDB: Object {
    @Persisted(primaryKey: true) var orderIdD: String
    @Persisted var participantCount: Int
    @Persisted var acitivityTitle: String
    @Persisted var activityThumb: Data?
    @Persisted var reservationDateString: String
    @Persisted var isVideoThumb: Bool
    
    convenience init(orderIdD: String, participantCount: Int, acitivityTitle: String, activityThumb: Data? = nil, reservationDateString: String, isVideoThumb: Bool) {
        self.init()
        self.orderIdD = orderIdD
        self.participantCount = participantCount
        self.acitivityTitle = acitivityTitle
        self.activityThumb = activityThumb
        self.reservationDateString = reservationDateString
        self.isVideoThumb = isVideoThumb
    }
}

extension MyOrderDB {
    var reservedDate: Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "yyyy년 M월 d일 a h:mm"
        formatter.timeZone = TimeZone.current
        
        return formatter.date(from: reservationDateString)
    }
    
    // Live Activity 시작 가능 여부
    var canStartLiveActivity: Bool {
        guard let reservedDate else { return false }
        
        let now = Date()
        let timeInterval = now.timeIntervalSince(reservedDate)
        
        // 예약 시간 1시간 전부터 예약 후 3시간까지
        let oneHourBefore: TimeInterval = -3600  // -1시간
        let threeHoursAfter: TimeInterval = 10800 // +3시간
        
        return timeInterval >= oneHourBefore && timeInterval <= threeHoursAfter
    }
}

