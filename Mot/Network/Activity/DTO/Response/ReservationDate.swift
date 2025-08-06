//
//  ReservationTime.swift
//  Mot
//
//  Created by 김정윤 on 8/6/25.
//

import Foundation

struct ReservationDate: Decodable {
    let itemName: String
    let times: [ReservationTime]

    enum CodingKeys: String, CodingKey {
        case itemName = "item_name"
        case times
    }
}

struct ReservationTime: Decodable {
    let time: String
    let isReserved: Bool

    enum CodingKeys: String, CodingKey {
        case time
        case isReserved = "is_reserved"
    }
}

extension ReservationDate {
    var formattedDateString: String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"

        let outputFormatter = DateFormatter()
        outputFormatter.locale = Locale(identifier: "ko_KR") // 한국어로 설정
        outputFormatter.dateFormat = "M월 d일"

        if let date = inputFormatter.date(from: itemName) {
            return outputFormatter.string(from: date)
        } else {
            return itemName // 실패 시 원본 반환
        }
    }
}

extension ReservationTime: Identifiable {
    public var id: Int { self.time.hashValue }
    
    var isAM: Bool { // 오전인지
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "ko_KR")
        
        guard let date = formatter.date(from: self.time) else {
            return false
        }
        
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: date)
        
        return hour < 12
    }
}

