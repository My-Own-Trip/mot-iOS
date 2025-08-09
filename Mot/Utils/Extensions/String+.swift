//
//  String+.swift
//  Mot
//
//  Created by 아라 on 8/10/25.
//

import Foundation

extension String {
    func toDate(_ format: _DateFormatter) -> Date? {
        _DateFormatter.standard.dateFormat = format.rawValue
        return _DateFormatter.standard.date(from: self)
    }
}
