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
        var list = List<Element>()
        list.append(objectsIn: self)
        return list
    }
}
