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
        return _DateFormatter.standard.date(from: self)
    }
    
    var isVideo: Bool {
        let ext = self.suffix(3)
        return ext == "mp4"
    }
    
    var thumbURL: URL? {
        @BundleWrapper(BundleData.baseURL) var baseURL
        return URL(string: baseURL + self)
    }
}
