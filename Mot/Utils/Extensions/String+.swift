//
//  String+.swift
//  Mot
//
//  Created by 김정윤 on 8/7/25.
//

import Foundation

extension String {
    func toDate(_ format: _DateFormatter) -> Date? {
        _DateFormatter.standard.dateFormat = format.rawValue
        _DateFormatter.standard.timeZone = TimeZone(identifier: "UTC")
        return _DateFormatter.standard.date(from: self)
    }
    
    func trimTrailingWhitespaces() -> String {
        var result = self
        while let last = result.last, last.isWhitespace {
            result.removeLast()
        }
        return result
    }
    
    var isVideo: Bool {
        let ext = self.suffix(3)
        return ext == "mp4"
    }
    
    var thumbURL: URL? {
        @BundleWrapper(BundleData.baseURL) var baseURL
        return URL(string: baseURL + self)
    }
    
    // 예약 날짜
    var formattedReservationDate: String {
        // "2025-07-01 10:00" -> "2025년 7월 1일 오전 10:00"
        _DateFormatter.standard.dateFormat = _DateFormatter.reservationDate.rawValue
        
        guard let date = _DateFormatter.standard.date(from: self) else { return "" }
        _DateFormatter.standard.locale = Locale(identifier: "ko_KR")
        _DateFormatter.standard.dateFormat = _DateFormatter.formattedReservationDate.rawValue

        return _DateFormatter.standard.string(from: date)
    }
    
    var convertedCreatedAt: String {
        let currentDate = Date()
        var createdAt = self
        
        if let createdDate = createdAt.toDate(.original) {
            let formatter = RelativeDateTimeFormatter()
            formatter.unitsStyle = .full
            createdAt = formatter.localizedString(for: createdDate, relativeTo: currentDate)
        }
        
        return createdAt
    }

}
