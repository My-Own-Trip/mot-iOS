//
//  TimeFormatManager.swift
//  Mot
//
//  Created by 김정윤 on 11/22/25.
//

import Foundation

struct TimeFormatManager {
    /// 시간을 "HH:MM:SS" 또는 "MM:SS" 형식으로 포맷
    /// - Parameter seconds: 남은 시간(초)
    /// - Returns: 포맷된 시간 문자열
    static func formatTime(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        let secs = Int(seconds) % 60
        
        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, secs)
        } else {
            return String(format: "%02d:%02d", minutes, secs)
        }
    }
    
    /// 시간을 간략하게 "Xh Ym" 또는 "Xm" 형식으로 포맷
    /// - Parameter seconds: 남은 시간(초)
    /// - Returns: 간략한 시간 문자열
    static func formatTimeCompact(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}
