//
//  Date+.swift
//  Mot
//
//  Created by 아라 on 8/10/25.
//

import Foundation

extension Date {
    func toString(_ format: _DateFormatter) -> String {
        _DateFormatter.standard.dateFormat = format.rawValue
        _DateFormatter.standard.locale = Locale(identifier: "ko_KR")
        _DateFormatter.standard.timeZone = TimeZone.current
        return _DateFormatter.standard.string(from: self)
    }
    
    func relativeString() -> String {
        let now = Date()
        let diff = now.timeIntervalSince(self)
        
        if abs(diff) < 60 * 60 * 24 { // 하루
            // 같은 분이면 지금
            if abs(diff) < 60 {
                return "지금"
            }
            
            let formatter = RelativeDateTimeFormatter()
            formatter.locale = Locale(identifier: "ko_KR")
            formatter.calendar.timeZone = TimeZone.current
            formatter.unitsStyle = .full
            
            return formatter.localizedString(for: self, relativeTo: now)
        } else if abs(diff) < 60 * 60 * 24 * 365 {
            return self.toString(.dateWithoutYear)
        } else {
            return self.toString(.date)
        }
    }
}
