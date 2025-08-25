//
//  Array+.swift
//  Mot
//
//  Created by 아라 on 8/17/25.
//

import Foundation
import RealmSwift

extension Array where Element: RealmCollectionValue {
    func toList() -> List<Element> {
        let list = List<Element>()
        list.append(objectsIn: self)
        return list
    }
}

extension Array where Element == ChatLogModel {
    func toChatElements() -> [ChatElement] {
        var elements: [ChatElement] = []
        var lastDate: String?

        for log in self.sorted(by: { $0.createdAt < $1.createdAt }) {
            let currentDate = log.createdDateText
            
            if lastDate != currentDate {
                elements.append(.date(currentDate))
                lastDate = currentDate
            }
            
            elements.append(.message(log))
        }

        return elements
    }
}

extension Array where Element == ChatElement {
    // [ChatElement] 두 배열을 합치는 메서드
    // self는 무조건 other보다 이전 시점의 값을 가지고 있을때
    // self의 마지막 요소는 무조건 message, other의 첫번째 요소는 무조건 date일거임
    func merged(with other: [ChatElement]) -> [ChatElement] {
        guard let last = self.last,
              case .message(let lastMessage) = last, // last가 message case일 때 lastMessage로 연관값 매핑
              let first = other.first,
              case .date(let firstDate) = first else { // first가 date case일 때 firstDate로 연관값 매핑
            return self + other // 위 과정 실패시 그냥 합치기
        }
        
        // 마지막 요소(message) 날짜랑 첫번째 요소(date) 날짜가 같으면
        if lastMessage.createdDateText == firstDate {
            return self + other.dropFirst() // date 지우고 합치기
        } else {
            return self + other // 다르면 그냥 합치기
        }
    }
}
