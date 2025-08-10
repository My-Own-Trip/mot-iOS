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
        return _DateFormatter.standard.string(from: self)
    }
}
