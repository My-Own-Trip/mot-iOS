//
//  _DateFormatter.swift
//  Mot
//
//  Created by 아라 on 8/10/25.
//

import Foundation

enum _DateFormatter: String {
    static let standard = DateFormatter()
    
    case original = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
    case date = "yyyy년 MM월 dd일"
    case dateWithoutYear = "M월 d일"
    case hour = "H시간"
    case minute = "m분"
    case chatTime = "a H:mm"
    case imageUploadDate = "yyyy-MM-dd HH:mm:ss"
    case reservationDate = "yyyy-MM-dd HH:mm"
    case formattedReservationDate = "yyyy년 M월 d일 a h:mm"
}
